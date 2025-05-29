-- cs_onboarding.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'customer_success',
    tags = ['bi_daily']
  )
}}

with

success_plan_history as (
    select
        success_plan_id,
        partition_date as status_movement_date

    from {{ ref('int_gainsight_success_plan_history') }}

    qualify
        success_plan_status in ('Planned', 'Planned OLD', 'In Progress')
        and lag(success_plan_status) over (partition by success_plan_id order by partition_date asc) in ('Not Started Yet', 'Not Started Yet OLD')
),

first_status_movement as (
    select
        success_plan_id,
        min(status_movement_date) as first_status_movement_date

    from success_plan_history

    group by 1
),

success_plan as (
    select
        sp.*,
        date_trunc(month, sp.actual_start_date) as actual_start_month,
        date_trunc(month, sp.closed_date) as closed_month,

        case
            when lower(sp.success_plan_type) in ('core', 'ic', 'eor', 'cor')
                then dateadd(day, 35, sp.of_expected_go_live_date)
            when lower(sp.success_plan_type) in ('gp', 'embedded payroll', 'managed usp', 'peo')
                then dateadd(day, -1, dateadd(month, 1, date_trunc(month, sp.of_expected_go_live_date)))
        end as delay_cutoff_date_sales,
        case
            when lower(sp.success_plan_type) in ('core', 'ic', 'eor', 'cor')
                then dateadd(day, 35, sp.current_expected_go_live_date)
            when lower(sp.success_plan_type) in ('gp', 'embedded payroll', 'managed usp', 'peo')
                then dateadd(day, -1, dateadd(month, 1, date_trunc(month, sp.current_expected_go_live_date)))
        end as delay_cutoff_date_current,
        case
            when lower(sp.success_plan_type) in ('core', 'ic', 'eor', 'cor')
                then dateadd(day, 35, sp.target_go_live_date)
            when lower(sp.success_plan_type) in ('gp', 'embedded payroll', 'managed usp', 'peo')
                then dateadd(day, -1, dateadd(month, 1, date_trunc(month, sp.target_go_live_date)))
        end as delay_cutoff_date_target,

        coalesce(
            delay_cutoff_date_target is not null
            and current_date > delay_cutoff_date_target,
            false
        ) as is_included_in_delay_analysis,

        fsm.first_status_movement_date,
        datediff(day, sp.created_date, fsm.first_status_movement_date) as days_obm_assigned_to_first_status_movement

    from
        {{ ref('int_gainsight_success_plan_by_product') }} as sp
        left join first_status_movement as fsm
            on sp.success_plan_id = fsm.success_plan_id
),

gainsight_activity_timeline as (
    select distinct
        success_plan_id,
        gainsight_latest_activity_date,
        current_notes_plain_text,
        current_onboarding_delay_reason,
        current_onboarding_timeline_update_type
    from {{ ref('gainsight_activity_timeline') }}
),

-- Entity specific CTEs
dim_legal_entity as (
    select *
    from {{ ref('dim_legal_entity') }}
),

dim_gp_entities as (
    select *
    from {{ ref('dim_gp_entities') }}
),

sp_enriched_by_entity as (
    select
        sp.*,
        case
            when lower(sp.success_plan_type) in ('gp', 'embedded payroll', 'managed usp') then dge.first_regular_approved_cycle_start_date::date
            when lower(sp.success_plan_type) = 'peo' then dle.first_peo_regular_cycle_start_date::date
            else sp.closed_date
        end as actual_go_live_date,

        actual_go_live_date is not null as is_onboarding_completed,

        -- Compares Sales Expected Go-live to Actual Go-live
        -- For Payroll: Both should be in the same month 
        -- For Core: Actual should be max 35 days after Initial Expected
        case
            when
                lower(sp.success_plan_type) not in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                then null
            when
                lower(sp.success_plan_type) in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                and sp.target_go_live_date is not null
                and actual_go_live_date is not null
                and actual_go_live_date <= sp.delay_cutoff_date_target
                then true
            else false
        end as is_completed_on_time,
        -- Compares Current Expected Go-live to Actual Go-live
        -- For Payroll: Both should be in the same month 
        -- For Core: Actual should be max 35 days after Current Expected
        case
            when
                lower(sp.success_plan_type) not in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                then null
            when
                lower(sp.success_plan_type) in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                and sp.current_expected_go_live_date is not null
                and actual_go_live_date is not null
                and actual_go_live_date <= sp.delay_cutoff_date_current
                then true
        end as is_commitment_delivery,

        case
            when
                lower(sp.success_plan_type) not in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                then null
            when
                lower(sp.success_plan_type) in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                and coalesce(actual_go_live_date, current_date) > sp.delay_cutoff_date_target
                then true
            else false
        end as is_onboarding_delayed,

        case
            when
                lower(sp.success_plan_type) not in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                then null
            when lower(sp.success_plan_type) in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                then datediff(day, sp.active_date, actual_go_live_date)
        end as days_onboarding_go_live,

        case
            when
                lower(sp.success_plan_type) not in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                or not is_onboarding_delayed
                then 0
            when lower(sp.success_plan_type) in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                then datediff(day, sp.delay_cutoff_date_target, coalesce(actual_go_live_date, current_date))
        end as days_onboarding_delay,

        case
            when
                lower(sp.success_plan_type) not in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                or sp.current_expected_go_live_date is null
                or sp.current_expected_go_live_date <= sp.delay_cutoff_date_target
                then 0
            when lower(sp.success_plan_type) in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                then datediff(day, sp.delay_cutoff_date_target, sp.current_expected_go_live_date)
        end as days_onboarding_delay_forecast

    from
        success_plan as sp
        left join dim_legal_entity as dle
            on
                sp.entity_id = dle.legal_entity_id
        left join dim_gp_entities as dge
            on
                sp.entity_id = dge.payroll_legal_entity_id
),

fact_revenues as (
    select
        frb.contract_id,
        min(ici.issued_at)::date as first_saas_revenue_invoice_issued_date,
        date_trunc('month', min(ici.issued_at))::date as first_contract_cycle_date

    from
        {{ ref('fact_revenues_base') }} as frb
        left join {{ ref('int_child_invoices') }} as ici
            on frb.invoice_id = ici.invoice_id
    where
        --frb.primary_product_code in ('ic', 'eor', 'shd')
        frb.contract_id is not null
        and frb.new_revenue_type = 'SaaS Subscription'

    group by all
),

contracts_activity as (
    select
        ic.contract_id,
        ic.organization_id,
        ic.client_legal_entity_id,
        case
            when
                ic.contract_type_main = 'ic'
                and ic.is_shielded = true
                then 'shield'
            when ic.is_usp_embedded_contract = true
                then 'usp'
            else ic.contract_type_main
        end as contract_type_main_adjusted,
        ic.contract_country as country,
        ic.created_at::date as created_date,
        date_trunc(month, ic.created_at::date) as created_month,
        ic.activated_at::date as activated_date,
        date_trunc(month, ic.activated_at::date) as activated_month,
        ic.start_date::date as start_date,
        date_trunc(month, ic.start_date::date) as start_month,
        ic.first_revenue_date::date as first_revenue_date,
        date_trunc(month, ic.first_revenue_date::date) as first_revenue_month,
        fr.first_saas_revenue_invoice_issued_date,
        date_trunc(month, fr.first_saas_revenue_invoice_issued_date) as first_saas_revenue_invoice_issued_month,
        fr.first_contract_cycle_date,
        date_trunc(month, fr.first_contract_cycle_date) as first_contract_cycle_month

    from
        {{ ref('int_contracts') }} as ic
        left join fact_revenues as fr
            on ic.contract_id = fr.contract_id

    where
        ic.activated_at is not null
),

spee_enriched_by_contract as (
    select
        spee.*,
        count(distinct contracts.contract_id) as activated_contracts,
        count(distinct case
            when
                (
                    spee.product in ('gp', 'peo', 'usp')
                    and coalesce(
                        contracts.first_contract_cycle_date, contracts.first_revenue_date, contracts.activated_date, contracts.created_date
                    ) between
                    dateadd(
                        month,
                        -1,
                        least(
                            coalesce(spee.actual_go_live_date, spee.current_expected_go_live_date, spee.of_expected_go_live_date),
                            spee.closed_date
                        )
                    )
                    and greatest(
                        coalesce(spee.actual_go_live_date, spee.current_expected_go_live_date, spee.of_expected_go_live_date),
                        spee.closed_date
                    )
                )
                or (
                    spee.product not in ('gp', 'peo', 'usp')
                    and coalesce(
                        contracts.first_contract_cycle_date, contracts.first_revenue_date, contracts.activated_date, contracts.created_date
                    ) between
                    least(
                        coalesce(spee.current_expected_go_live_date, spee.of_expected_go_live_date),
                        spee.closed_date
                    )
                    and greatest(
                        coalesce(spee.of_expected_go_live_date, spee.of_expected_go_live_date),
                        spee.closed_date
                    )
                )
                then contracts.contract_id
        end) as activated_contracts_project_duration,
        count(distinct case
            when
                (
                    spee.product in ('gp', 'peo', 'usp')
                    and coalesce(
                        contracts.first_contract_cycle_month, contracts.first_revenue_month, contracts.activated_month, contracts.created_month
                    ) between
                    dateadd(
                        month,
                        -1,
                        date_trunc(
                            month,
                            least(
                                coalesce(spee.actual_go_live_date, spee.current_expected_go_live_date, spee.of_expected_go_live_date),
                                spee.closed_date
                            )
                        )
                    )
                    and date_trunc(
                        month,
                        least(
                            coalesce(spee.actual_go_live_date, spee.current_expected_go_live_date, spee.of_expected_go_live_date),
                            spee.closed_date
                        )
                    )
                )
                or (
                    spee.product not in ('gp', 'peo', 'usp')
                    and coalesce(
                        contracts.first_contract_cycle_month, contracts.first_revenue_month, contracts.activated_month, contracts.created_month
                    )
                    = date_trunc(
                        month,
                        least(
                            coalesce(spee.current_expected_go_live_date, spee.of_expected_go_live_date),
                            spee.closed_date
                        )
                    )
                )
                then contracts.contract_id
        end) as activated_contracts_first_cycle

    from
        sp_enriched_by_entity as spee
        left join contracts_activity as contracts on
            spee.organization_id = contracts.organization_id
            and spee.product = contracts.contract_type_main_adjusted
            and (
                (
                    spee.product in ('gp', 'peo', 'usp')
                    and coalesce(
                        contracts.first_contract_cycle_date, contracts.first_revenue_date, contracts.activated_date, contracts.created_date
                    ) between
                    dateadd(
                        month,
                        -1,
                        date_trunc(
                            month,
                            least(
                                coalesce(spee.actual_go_live_date, spee.current_expected_go_live_date, spee.of_expected_go_live_date),
                                spee.closed_date
                            )
                        )
                    )
                    and dateadd(
                        month,
                        3,
                        date_trunc(
                            month,
                            greatest(
                                coalesce(spee.actual_go_live_date, spee.current_expected_go_live_date, spee.of_expected_go_live_date),
                                spee.closed_date
                            )
                        )
                    )
                    and (
                        spee.entity_id = contracts.client_legal_entity_id
                        or spee.country_code = contracts.country
                    )
                )
                or (
                    spee.product not in ('gp', 'peo', 'usp')
                    and coalesce(
                        contracts.first_contract_cycle_date, contracts.first_revenue_date, contracts.activated_date, contracts.created_date
                    ) between
                    date_trunc(
                        month,
                        least(
                            coalesce(spee.current_expected_go_live_date, spee.of_expected_go_live_date),
                            spee.closed_date
                        )
                    )
                    and dateadd(
                        month,
                        3,
                        date_trunc(
                            month,
                            greatest(
                                coalesce(spee.current_expected_go_live_date, spee.of_expected_go_live_date),
                                spee.closed_date
                            )
                        )
                    )
                )
            )

    group by all
),

orgs_with_obm_preventable_delays as (
    select coalesce(ic.organization_id, ijdi.ea_redlining_organization_id, ijdi.opsf_org_id) as organization_id

    from
        {{ ref('int_jira_deel__issues') }} as ijdi
        left join {{ ref('int_contracts') }} as ic
            on ijdi.contract_oid = ic.contract_oid

    where
        lower(ijdi.customfield_16781_onboarding_is_delay_preventable_by_obm) = 'yes'
),

--------------------

final as (
    select
        --IDs
        speeec.unique_key,
        speeec.success_plan_id,
        speeec.gs_creator_id,
        speeec.sf_owner_id,
        speeec.gs_owner_id,
        speeec.pim_id,
        speeec.gs_manager_id,
        speeec.success_plan_type_id,
        speeec.gs_company_id,
        speeec.organization_id,
        speeec.sf_account_id,
        speeec.entity_id,
        speeec.status_id,
        speeec.sf_opportunity_id,
        speeec.cor_opportunity_line_item_id,
        speeec.eor_opportunity_line_item_id,
        speeec.gp_opportunity_line_item_id,
        speeec.ic_opportunity_line_item_id,
        speeec.peo_opportunity_line_item_id,
        speeec.usp_opportunity_line_item_id,
        speeec.onboarding_project_id,

        -- Strings
        speeec.success_plan_name,
        speeec.success_plan_country,
        speeec.country_code,
        speeec.success_plan_location,
        speeec.location_code,
        speeec.success_plan_type,
        speeec.success_plan_status,
        speeec.entity_name,
        speeec.success_plan_url,
        speeec.prmpim_email,
        speeec.prm_1_email,
        speeec.prm_2_email,
        speeec.pim_1_email,
        speeec.pim_2_email,
        speeec.onboarding_journey,
        speeec.obm_pulse,
        speeec.owner_email,
        speeec.owner_name,
        speeec.manager_email,
        speeec.manager_name,
        speeec.pim_email,
        speeec.pim_name,
        speeec.pim_manager_email,
        speeec.pim_manager_name,
        speeec.product,
        speeec.onboarding_project_name,
        speeec.kickoff_status,
        speeec.payroll_activation_status,
        speeec.payroll_discovery_call_status,
        speeec.onboarding_status,
        speeec.document_submission_status,
        speeec.deposit_payment_status,
        speeec.pay_pro_setup,
        speeec.review_benefits_requirements,
        speeec.future_benefits_deduction_alignment,
        speeec.benefits_deduction_setup_status,
        speeec.ytdparallel_data_review_status,
        speeec.state_and_local_registration_status,
        speeec.deel_training_status,
        speeec.pim_first_payroll_status,
        speeec.onboarding_internal_handover_status,
        speeec.employees_onboarding_status,
        gat.current_notes_plain_text,
        gat.current_onboarding_delay_reason,
        gat.current_onboarding_timeline_update_type,
        speeec.monday_com_board,

        -- Numbers
        speeec.sales_expected_total_quantity,
        speeec.sales_expected_first_pay_cycle_quantity,
        speeec.employees_onboarded,
        speeec.sales_price_cpq,
        speeec.activated_contracts,
        speeec.activated_contracts_project_duration,
        speeec.activated_contracts_first_cycle,
        speeec.initial_mrr_sales,
        speeec.initial_mrr_obm,
        speeec.activated_contracts * speeec.sales_price_cpq as realized_mrr,
        speeec.onboarding_complexity_score,
        speeec.days_obm_assigned_to_first_status_movement,
        speeec.days_obm_assigned_to_in_progress,
        speeec.target_gld_delta,
        speeec.days_onboarding_closure,
        speeec.days_onboarding_go_live,
        speeec.days_onboarding_delay,
        speeec.days_onboarding_delay_forecast,

        -- Booleans
        speeec.is_created,
        speeec.is_open,
        speeec.is_cancelled,
        speeec.is_closed,
        speeec.is_high_potential_account,
        speeec.has_target_gld_delta,
        speeec.is_included_in_delay_analysis,
        speeec.is_onboarding_completed,
        speeec.is_completed_on_time,
        iff(owopd.organization_id is not null, true, speeec.is_completed_on_time) as is_completed_on_time_excluding_delays,
        speeec.is_commitment_delivery,
        iff(owopd.organization_id is not null, true, speeec.is_commitment_delivery) as is_commitment_delivery_excluding_delays,
        speeec.is_onboarding_delayed,
        coalesce(lower(gat.current_onboarding_delay_reason) like '%client%', false) as is_client_delay,

        -- Dates
        speeec.actual_start_date,
        speeec.created_date,
        speeec.first_status_movement_date,
        speeec.active_date,
        speeec.cancelled_date,
        speeec.closed_date,
        speeec.target_first_payment_date,
        speeec.of_expected_go_live_date,
        speeec.current_expected_go_live_date,
        speeec.target_go_live_date,
        speeec.latest_commitment_month,
        speeec.delay_cutoff_date_sales,
        speeec.delay_cutoff_date_current,
        speeec.delay_cutoff_date_target,
        speeec.actual_go_live_date,
        gat.gainsight_latest_activity_date,

        -- Timestamps
        speeec.created_at,
        speeec.updated_at

    from spee_enriched_by_contract as speeec
        left join gainsight_activity_timeline as gat
            on speeec.success_plan_id = gat.success_plan_id
        left join orgs_with_obm_preventable_delays as owopd
            on speeec.organization_id = owopd.organization_id
)

select *
from final
