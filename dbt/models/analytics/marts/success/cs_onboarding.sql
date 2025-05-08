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
        date_trunc(month, sp.start_date) as start_month,
        date_trunc(month, sp.closed_date) as closed_month,

        case
            when lower(sp.success_plan_type) in ('core', 'ic', 'eor', 'cor')
                then dateadd(day, 35, sp.sales_expected_go_live_date)
            when lower(sp.success_plan_type) in ('gp', 'embedded payroll', 'managed usp', 'peo')
                then dateadd(day, -1, dateadd(month, 1, date_trunc(month, sp.sales_expected_go_live_date)))
        end as delay_cutoff_date_sales,
        case
            when lower(sp.success_plan_type) in ('core', 'ic', 'eor', 'cor')
                then dateadd(day, 35, sp.current_expected_go_live_date)
            when lower(sp.success_plan_type) in ('gp', 'embedded payroll', 'managed usp', 'peo')
                then dateadd(day, -1, dateadd(month, 1, date_trunc(month, sp.current_expected_go_live_date)))
        end as delay_cutoff_date_current,

        coalesce(
            delay_cutoff_date_sales is not null
            and current_date > delay_cutoff_date_sales,
            false
        ) as is_included_in_delay_analysis_sales,
        coalesce(
            delay_cutoff_date_sales is not null
            and current_date > delay_cutoff_date_current,
            false
        ) as is_included_in_delay_analysis_current,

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
        end as actual_go_live_date_corrected,

        actual_go_live_date_corrected is not null as is_onboarding_completed,

        -- Compares Sales Expected Go-live to Actual Go-live
        -- For Payroll: Both should be in the same month 
        -- For Core: Actual should be max 35 days after Initial Expected
        case
            when
                lower(sp.success_plan_type) not in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                then null
            when
                lower(sp.success_plan_type) in ('core', 'ic', 'eor', 'cor', 'peo', ' gp', 'embedded payroll', 'managed usp')
                and sp.sales_expected_go_live_date is not null
                and actual_go_live_date_corrected is not null
                and actual_go_live_date_corrected <= sp.delay_cutoff_date_sales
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
                and actual_go_live_date_corrected is not null
                and actual_go_live_date_corrected <= sp.delay_cutoff_date_current
                then true
        end as is_commitment_delivery,

        case
            when
                lower(sp.success_plan_type) not in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                then null
            when
                lower(sp.success_plan_type) in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                and coalesce(actual_go_live_date_corrected, current_date) > sp.delay_cutoff_date_sales
                then true
            else false
        end as is_onboarding_delayed_sales,
        case
            when
                lower(sp.success_plan_type) not in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                then null
            when
                lower(sp.success_plan_type) in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                and coalesce(actual_go_live_date_corrected, current_date) > sp.delay_cutoff_date_current
                then true
            else false
        end as is_onboarding_delayed_current,

        case
            when
                lower(sp.success_plan_type) not in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                then null
            when lower(sp.success_plan_type) in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                then datediff(day, sp.active_date, actual_go_live_date_corrected)
        end as days_onboarding_completion,

        case
            when
                lower(sp.success_plan_type) not in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                or not is_onboarding_delayed_sales
                then 0
            when lower(sp.success_plan_type) in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                then datediff(day, sp.delay_cutoff_date_sales, coalesce(actual_go_live_date_corrected, current_date))
        end as days_onboarding_delay_sales,
        case
            when
                lower(sp.success_plan_type) not in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                or not is_onboarding_delayed_current
                then 0
            when lower(sp.success_plan_type) in ('core', 'ic', 'eor', 'cor', 'peo', 'gp', 'embedded payroll', 'managed usp')
                then datediff(day, sp.delay_cutoff_date_current, coalesce(actual_go_live_date_corrected, current_date))
        end as days_onboarding_delay_current

    from
        success_plan as sp
        left join dim_legal_entity as dle
            on
                sp.entity_id = dle.legal_entity_id
        left join dim_gp_entities as dge
            on
                sp.entity_id = dge.payroll_legal_entity_id
),

contracts_activity as (
    select
        contract_id,
        organization_id,
        client_legal_entity_id,
        case
            when
                contract_type_main = 'ic'
                and is_shielded = true
                then 'shield'
            when is_usp_embedded_contract = true
                then 'usp'
            else contract_type_main
        end as contract_type_main,
        contract_country as country,
        created_at::date as created_date,
        date_trunc(month, created_at::date) as created_month,
        activated_at::date as activated_date,
        date_trunc(month, activated_at::date) as activated_month,
        start_date::date as start_date,
        date_trunc(month, start_date::date) as start_month,
        first_revenue_date::date as first_revenue_date,
        date_trunc(month, first_revenue_date::date) as first_revenue_month
    from {{ ref('int_contracts') }}
    where activated_at is not null
),

/*
success_plan_enriched_by_contract as (
    select
        success_plan.*,
        count(distinct contracts.contract_id) as activated_contracts

    from
        spec_enriched_by_entity as success_plan
        left join contracts_activity as contracts
            on
                success_plan.organization_id = contracts.organization_id
                and (
                    case
                        when coalesce(success_plan.actual_start_month, success_plan.start_month) = success_plan.closed_month
                            then contracts.activated_month between dateadd(month, -1, success_plan.closed_month) and success_plan.closed_month
                        else
                            contracts.activated_month between coalesce(success_plan.actual_start_month, success_plan.start_month) and coalesce(
                                success_plan.closed_month, date_trunc(month, current_date)
                            )
                    end
                )
                -- Adjust contract activation monthly to account for minor discrepancies between the start/end dates of the success plan (SP) and the contract.

                -- In some cases, employees may be onboarded without OBMs formally starting the SP, leading to SPs being opened and closed within a few days.
                -- In these cases, we consider contract activation in both the closing month and the prior month.

                -- Otherwise, contract activation should align with the interval between the start and completion of the SP,
                -- ideally using the actual start date - the date when the OBM completed the first task.
                -- However, this date is inconsistently available as it was introduced later.
                and (
                    (
                        success_plan.product = 'gp'
                        and success_plan.product = contracts.contract_type_main
                        -- As per Daniel Ko's feedback, location_gc (success_plan_location,location_code) is more accurate than country_gc (success_plan_country,country_code). However, I am not sure if this is necessarily the case for GP specifically - do we need to adjust anything here?
                        and (success_plan.entity_id = contracts.client_legal_entity_id or success_plan.country_code = contracts.country) -- match country if the entity_id is not available in the success plan
                    )
                    or
                    (
                        success_plan.product != 'gp'
                        and success_plan.product = contracts.contract_type_main
                    )
                )
    group by all
),
*/

spee_enriched_by_contract as (
    select
        spee.*,
        count(distinct contracts.contract_id) as activated_contracts,
        count(distinct case
            when
                (
                    spee.product in ('gp', 'peo', 'usp')
                    and coalesce(contracts.first_revenue_date, contracts.activated_month, contracts.created_month) between
                    least(
                        coalesce(spee.actual_go_live_date_corrected, spee.current_expected_go_live_date, spee.sales_expected_go_live_date),
                        spee.closed_date
                    )
                    and greatest(
                        coalesce(spee.actual_go_live_date_corrected, spee.current_expected_go_live_date, spee.sales_expected_go_live_date),
                        spee.closed_date
                    )
                )
                or (
                    spee.product not in ('gp', 'peo', 'usp')
                    and coalesce(contracts.first_revenue_date, contracts.activated_month, contracts.created_month) between
                    least(
                        coalesce(spee.current_expected_go_live_date, spee.sales_expected_go_live_date),
                        spee.closed_date
                    )
                    and greatest(
                        coalesce(spee.sales_expected_go_live_date, spee.sales_expected_go_live_date),
                        spee.closed_date
                    )
                )
                then contracts.contract_id
        end) as activated_contracts_project_duration,
        count(distinct case
            when
                (
                    spee.product in ('gp', 'peo', 'usp')
                    and coalesce(contracts.first_revenue_month, contracts.activated_month, contracts.created_month)
                    = date_trunc(
                        month,
                        least(
                            coalesce(spee.actual_go_live_date_corrected, spee.current_expected_go_live_date, spee.sales_expected_go_live_date),
                            spee.closed_date
                        )
                    )
                )
                or (
                    spee.product not in ('gp', 'peo', 'usp')
                    and coalesce(contracts.first_revenue_month, contracts.activated_month, contracts.created_month)
                    = date_trunc(
                        month,
                        least(
                            coalesce(spee.current_expected_go_live_date, spee.sales_expected_go_live_date),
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
            and spee.product = contracts.contract_type_main
            and (
                (
                    spee.product in ('gp', 'peo', 'usp')
                    and coalesce(contracts.first_revenue_month, contracts.activated_month, contracts.created_month) between
                    date_trunc(
                        month,
                        least(
                            coalesce(spee.actual_go_live_date_corrected, spee.current_expected_go_live_date, spee.sales_expected_go_live_date),
                            spee.closed_date
                        )
                    )
                    and dateadd(
                        month,
                        3,
                        date_trunc(
                            month,
                            greatest(
                                coalesce(spee.actual_go_live_date_corrected, spee.current_expected_go_live_date, spee.sales_expected_go_live_date),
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
                    and coalesce(contracts.first_revenue_month, contracts.activated_month, contracts.created_month) between
                    date_trunc(
                        month,
                        least(
                            coalesce(spee.current_expected_go_live_date, spee.sales_expected_go_live_date),
                            spee.closed_date
                        )
                    )
                    and dateadd(
                        month,
                        3,
                        date_trunc(
                            month,
                            greatest(
                                coalesce(spee.current_expected_go_live_date, spee.sales_expected_go_live_date),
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
        speeec.current_status,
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
        speeec.percent_complete,
        speeec.days_obm_assigned_to_first_status_movement,
        speeec.days_obm_assigned_to_in_progress,
        speeec.days_onboarding_extended,
        speeec.days_onboarding_closure,
        speeec.days_onboarding_completion,
        speeec.days_onboarding_delay_sales,
        speeec.days_onboarding_delay_current,

        -- Booleans
        speeec.is_created,
        speeec.is_open,
        speeec.is_due,
        speeec.is_overdue,
        speeec.is_cancelled,
        speeec.is_closed,
        speeec.is_high_potential_account,
        speeec.is_onboarding_extended,
        speeec.is_included_in_delay_analysis_sales,
        speeec.is_included_in_delay_analysis_current,
        speeec.is_onboarding_completed,
        speeec.is_completed_on_time,
        iff(owopd.organization_id is not null, true, speeec.is_completed_on_time) as is_completed_on_time_excluding_delays,
        speeec.is_commitment_delivery,
        iff(owopd.organization_id is not null, true, speeec.is_commitment_delivery) as is_commitment_delivery_excluding_delays,
        speeec.is_onboarding_delayed_sales,
        speeec.is_onboarding_delayed_current,
        coalesce(lower(gat.current_onboarding_delay_reason) like '%client%', false) as is_client_delay,

        -- Dates
        speeec.start_date,
        speeec.actual_start_date,
        speeec.due_date,
        speeec.created_date,
        speeec.first_status_movement_date,
        speeec.active_date,
        speeec.cancelled_date,
        speeec.closed_date,
        speeec.current_expected_go_live_date,
        speeec.target_first_payment_date,
        speeec.expected_first_payroll_start_date,
        speeec.sales_expected_go_live_date,
        speeec.latest_commitment_month,
        speeec.delay_cutoff_date_sales,
        speeec.delay_cutoff_date_current,
        speeec.actual_go_live_date_corrected,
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
