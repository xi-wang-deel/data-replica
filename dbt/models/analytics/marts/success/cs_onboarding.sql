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

success_plan as (
    select
        *,
        date_trunc(month, actual_start_date) as actual_start_month,
        date_trunc(month, closed_date) as closed_month,

        iff(
            success_plan_type in ('Core', 'IC', 'EOR', 'COR', 'GP', 'Embedded Payroll', 'Managed USP', 'PEO'),
            dateadd(day, -1, dateadd(month, 1, date_trunc(month, of_expected_go_live_date))),
            null
        ) as delay_cutoff_date_sales,
        iff(
            success_plan_type in ('Core', 'IC', 'EOR', 'COR', 'GP', 'Embedded Payroll', 'Managed USP', 'PEO'),
            dateadd(day, -1, dateadd(month, 1, date_trunc(month, current_expected_go_live_date))),
            null
        ) as delay_cutoff_date_current,
        case
            when success_plan_type in ('Core', 'IC', 'EOR', 'COR', 'GP', 'Embedded Payroll', 'Managed USP', 'PEO')
                then dateadd(day, -1, dateadd(month, 1, date_trunc(month, target_go_live_date)))
            when success_plan_type in ('HRIS', 'Deel Engage', 'Deel ATS', 'WFP', 'Compensation')
                then dateadd(day, 14, target_go_live_date)
            else null
        end as delay_cutoff_date_target

    from {{ ref('int_gainsight_success_plan_by_product') }}
),

gainsight_activity_timeline as (
    select
        success_plan_id,
        activity_date as latest_onboarding_timeline_update_date,
        notes_plain_text as current_notes_plain_text,
        onboarding_delay_reason as current_onboarding_delay_reason,
        onboarding_timeline_update_type as current_onboarding_timeline_update_type

    from {{ ref('int_gainsight_activity_timeline') }}
    
    where type_name = 'Onboarding Timeline Update'

    qualify row_number() over (partition by success_plan_id order by activity_date desc) = 1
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
            when lower(sp.success_plan_type) in ('gp', 'embedded payroll', 'managed usp') 
                then dge.first_regular_approved_cycle_start_date::date
            when lower(sp.success_plan_type) = 'peo' 
                then dle.first_peo_regular_cycle_start_date::date
            when lower(sp.success_plan_type) in ('hris', 'deel engage', 'deel ats', 'wfp', 'compensation')
                then sp.closed_date
            else null
        end as actual_go_live_date,

        -- Since there is no direct way to connect success plans with contracts, we must use a date based approach

        -- For payroll success plans:
        -- * The attribution window doesn't have a beginning
        -- * The attribution window ends 4 months after the 1st day of the month of the Actual Go-Live Date 
        -- (default to Current Expected Go-Live Date / OF Expected Go-Live Date) or Closed Date - whichever is greater
        dateadd(
            month,
            4,
            date_trunc(
                month,
                greatest(
                    coalesce(
                        actual_go_live_date,
                        sp.current_expected_go_live_date,
                        sp.of_expected_go_live_date
                    ),
                    coalesce(
                        sp.closed_date,
                        '1900-01-01'
                    )
                )
            )
        ) as attribution_window_end_payroll,

        -- For other success plans:
        -- * The attribution window begins on the 1st day of the month of the Created Date
        -- * The attribution window ends 4 months after the 1st day of the month of the Closed Date
        date_trunc(
            month,
            sp.created_date
        ) as attribution_window_beginning_other,
        dateadd(
            month,
            4,
            date_trunc(
                month,
                sp.closed_date
            )
        ) as attribution_window_end_other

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
        --frb.primary_product_code in ('ic', 'eor', 'cor')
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
        date_trunc(month, fr.first_contract_cycle_date) as first_contract_cycle_month,

        -- In order to attribute contracts to any given success plan, they must fall within the latter's
        -- attribution window.
        -- However, depending on the product, the contract dates to be taken into account will vary
        -- (reason being that different contracts for different products "start" / are activated in different ways)

        -- For payroll contracts, the most relevant date is the First Contract Cycle Date
        -- (fallback to First Revenue Date / Activated Date / Created Date)
        coalesce(
            fr.first_contract_cycle_date,
            ic.first_revenue_date::date,
            ic.activated_at::date,
            ic.created_at::date
        ) as contract_attribution_date_payroll,
        date_trunc(month, contract_attribution_date_payroll) as contract_attribution_month_payroll,

        -- For other contracts, the most relevant date is the Start Date
        -- (fallback to First Contract Cycle Date / First Revenue Date)
        coalesce(
            ic.start_date::date,
            fr.first_contract_cycle_date,
            ic.first_revenue_date::date
        ) as contract_attribution_date_other,
        date_trunc(month, contract_attribution_date_other) as contract_attribution_month_other

    from
        {{ ref('int_contracts') }} as ic
        left join fact_revenues as fr
            on ic.contract_id = fr.contract_id

    where
        ic.activated_at is not null
),

-- For payroll success plans:
-- * The contract attribution window depends on Actual Go-Live Date
-- * Actual Go-Live Date does NOT depend on contract attribution
-- Therefore, we can immediately calculate Activated Contracts / Activated Contracts Project Duration / Activated Contracts First Cycle
spee_enriched_by_contract_payroll as (
    select
        spee.* exclude (actual_go_live_date),
        spee.actual_go_live_date,
        count(distinct contracts.contract_id) as activated_contracts,
        count(distinct case
            when
                contracts.contract_attribution_month_payroll <= date_trunc(
                    month,
                    greatest(
                        spee.actual_go_live_date,
                        coalesce(
                            spee.closed_date,
                            '1900-01-01'
                        )
                    )
                )
                then contracts.contract_id
        end) as activated_contracts_project_duration,
        count(distinct case
            when
                contracts.contract_attribution_month_payroll <= date_trunc(
                    month,
                    spee.actual_go_live_date
                )
                then contracts.contract_id
        end) as activated_contracts_first_cycle

    from
        sp_enriched_by_entity as spee
        left join contracts_activity as contracts on
            spee.organization_id = contracts.organization_id
            and spee.primary_product_code = contracts.contract_type_main_adjusted
            and (
                spee.entity_id = contracts.client_legal_entity_id
                or spee.country_code = contracts.country
            )
            and spee.attribution_window_end_payroll >= contracts.contract_attribution_date_payroll

    where
        lower(spee.success_plan_type) in ('gp', 'embedded payroll', 'managed usp', 'peo')

    group by all
),

-- For other success plans:
-- * The contract attribution window does NOT depend on Actual Go-Live Date
-- * The sub-windows for Activated Contracts Project Duration / Activated Contracts First Cycle depend on Actual Go-Live Date
-- * Actual Go-Live Date also depends on contract attribution
-- Therefore, we must start by calculating Actual Go-Live Date 
-- by looking at the minimum Contract Attribution Date within the attribution window...
spee_enriched_by_contract_core_stg1 as (
    select
        spee.* exclude (actual_go_live_date),
        min(contracts.contract_attribution_date_other) as actual_go_live_date,
        count(distinct contracts.contract_id) as activated_contracts

    from
        sp_enriched_by_entity as spee
        left join contracts_activity as contracts on
            spee.organization_id = contracts.organization_id
            and spee.primary_product_code = contracts.contract_type_main_adjusted
            and spee.attribution_window_beginning_other <= contracts.contract_attribution_date_other
            and spee.attribution_window_end_other >= contracts.contract_attribution_date_other

    where
        lower(spee.success_plan_type) in ('core', 'ic', 'eor', 'cor')

    group by all
),

-- ... and only then can we calculate Activated Contracts Project Duration / Activated Contracts First Cycle
spee_enriched_by_contract_core_stg2 as (
    select
        speeeco1.*,
        count(distinct case
            when
                contracts.contract_attribution_month_other between date_trunc(
                    month,
                    least(
                        speeeco1.actual_go_live_date,
                        speeeco1.closed_date
                    )
                ) and date_trunc(
                    month,
                    greatest(
                        speeeco1.actual_go_live_date,
                        speeeco1.closed_date
                    )
                )
                then contracts.contract_id
        end) as activated_contracts_project_duration,
        count(distinct case
            when
                contracts.contract_attribution_month_other = date_trunc(
                    month,
                    speeeco1.actual_go_live_date
                )
                then contracts.contract_id
        end) as activated_contracts_first_cycle

    from
        spee_enriched_by_contract_core_stg1 as speeeco1
        left join contracts_activity as contracts on
            speeeco1.organization_id = contracts.organization_id
            and speeeco1.primary_product_code = contracts.contract_type_main_adjusted
            and speeeco1.attribution_window_beginning_other <= contracts.contract_attribution_date_other
            and speeeco1.attribution_window_end_other >= contracts.contract_attribution_date_other

    group by all
),

spee_enriched_by_contract_other as (
    select
        spee.* exclude (actual_go_live_date),
        spee.actual_go_live_date,
        null as activated_contracts,
        null as activated_contracts_project_duration,
        null as activated_contracts_first_cycle
    
    from
        sp_enriched_by_entity as spee

    where success_plan_type not in ('GP', 'Embedded Payroll', 'Managed USP', 'PEO', 'Core', 'IC', 'EOR', 'COR')
),

spee_enriched_by_contract_union as (
    select * from spee_enriched_by_contract_payroll

    union all

    select * from spee_enriched_by_contract_core_stg2

    union all

    select * from spee_enriched_by_contract_other
),

spee_enriched_by_contract as (
    select
        * exclude (attribution_window_end_payroll, attribution_window_beginning_other, attribution_window_end_other),
        actual_go_live_date is not null as is_onboarding_completed,

        coalesce(
            delay_cutoff_date_target is not null
            and (
                current_date > delay_cutoff_date_target
                or (
                    actual_go_live_date is not null
                    and actual_go_live_date <= delay_cutoff_date_target
                )
            ),
            false
        ) as is_included_in_delay_analysis,

        -- Compares Target Expected Go-live to Actual Go-live
        case
            when 
                not is_included_in_delay_analysis
                then null
            when 
                is_included_in_delay_analysis
                and target_go_live_date is not null
                and actual_go_live_date is not null
                and actual_go_live_date <= delay_cutoff_date_target
                then true
            else false
        end as is_completed_on_time,
        -- Compares Current Expected Go-live to Actual Go-live
        case
            when
                success_plan_type not in ('Core', 'IC', 'EOR', 'COR', 'PEO', 'GP', 'Embedded Payroll', 'Managed USP')
                then null
            when
                success_plan_type in ('Core', 'IC', 'EOR', 'COR', 'PEO', 'GP', 'Embedded Payroll', 'Managed USP')
                and current_expected_go_live_date is not null
                and actual_go_live_date is not null
                and actual_go_live_date <= delay_cutoff_date_current
                then true
        end as is_commitment_delivery,

        case
            when 
                not is_included_in_delay_analysis
                then null
            when
                is_included_in_delay_analysis
                and coalesce(actual_go_live_date, current_date) > delay_cutoff_date_target
                then true
            else false
        end as is_onboarding_delayed,

        case
            when
                not is_included_in_delay_analysis
                then null
            when 
                is_included_in_delay_analysis
                then datediff(day, active_date, actual_go_live_date)
        end as days_onboarding_go_live,

        case
            when
                not is_included_in_delay_analysis
                or not is_onboarding_delayed
                then 0
            when 
                is_included_in_delay_analysis
                then datediff(day, delay_cutoff_date_target, coalesce(actual_go_live_date, current_date))
        end as days_onboarding_delay,

        case
            when
                not is_included_in_delay_analysis
                or current_expected_go_live_date is null
                or current_expected_go_live_date <= delay_cutoff_date_target
                then 0
            when
                is_included_in_delay_analysis
                then datediff(day, delay_cutoff_date_target, current_expected_go_live_date)
        end as days_onboarding_delay_forecast,

        case
            when
                not is_included_in_delay_analysis
                or not is_onboarding_delayed
                then 0
            when 
                is_included_in_delay_analysis
                then datediff(day, target_go_live_date, coalesce(actual_go_live_date, current_date))
        end as days_onboarding_delay_full

    from
        spee_enriched_by_contract_union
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
        speeec.primary_product_code,
        speeec.pim_implementation_type,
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
        speeec.obm_expected_first_pay_cycle_quantity,
        speeec.sales_price_cpq,
        speeec.activated_contracts,
        speeec.activated_contracts_project_duration,
        speeec.activated_contracts_first_cycle,
        speeec.initial_mrr_sales,
        speeec.obm_expected_first_pay_cycle_mrr,
        speeec.activated_contracts * speeec.sales_price_cpq as realized_mrr,
        speeec.activated_contracts_project_duration * speeec.sales_price_cpq as realized_mrr_project_duration,
        speeec.activated_contracts_first_cycle * speeec.sales_price_cpq as realized_mrr_first_cycle,
        speeec.onboarding_complexity_score,
        speeec.hours_system_sync,
        speeec.days_obm_assigned_to_first_status_movement,
        speeec.days_obm_assigned_to_in_progress,
        speeec.target_gld_delta,
        speeec.days_onboarding_closure,
        speeec.days_onboarding_go_live,
        speeec.days_onboarding_delay,
        speeec.days_onboarding_delay_forecast,
        speeec.days_onboarding_delay_full,
        speeec.complexity_index,
        speeec.count_parallel_runs,

        -- Booleans
        speeec.is_created,
        speeec.is_open,
        speeec.is_cancelled,
        speeec.is_closed,
        speeec.is_high_potential_account,
        speeec.has_target_gld_delta,
        speeec.is_rapid_implementation,
        speeec.is_onboarding_completed,
        speeec.is_included_in_delay_analysis,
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
        gat.latest_onboarding_timeline_update_date,

        -- Timestamps
        speeec.created_at,
        speeec.updated_at,
        speeec.onboarding_assignment_timestamp

    from spee_enriched_by_contract as speeec
        left join gainsight_activity_timeline as gat
            on speeec.success_plan_id = gat.success_plan_id
        left join orgs_with_obm_preventable_delays as owopd
            on speeec.organization_id = owopd.organization_id
)

select *
from final