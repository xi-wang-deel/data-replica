-- cs_onboarding.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'customer_success',
    tags = ['bi_daily']
  )
}}

with success_plan as (
    select
        *,
        date_trunc(month, actual_start_date) as actual_start_month,
        date_trunc(month, start_date) as start_month,
        date_trunc(month, closed_date) as closed_month
    from {{ ref('int_gainsight_success_plan_by_product') }}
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

--------------------

-- Contract specific CTEs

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
        date_trunc(month, activated_at::date) as activated_month
    from {{ ref('int_contracts') }}
    where activated_at is not null
),

success_plan_enriched_by_contract as (
    select
        success_plan.*,
        count(distinct contracts.contract_id) as activated_contracts

    from
        success_plan as success_plan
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
                /*
                 * Adjust contract activation monthly to account for minor discrepancies between the start/end dates of the success plan (SP) and the contract.
                 *
                 * In some cases, employees may be onboarded without OBMs formally starting the SP, leading to SPs being opened and closed within a few days.
                 * In these cases, we consider contract activation in both the closing month and the prior month.
                 *
                 * Otherwise, contract activation should align with the interval between the start and completion of the SP,
                 * ideally using the actual start date - the date when the OBM completed the first task.
                 * However, this date is inconsistently available as it was introduced later.
                 */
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
--------------------

-- Entity specific CTEs

dim_legal_entity as (
    select *
    from {{ ref('dim_legal_entity') }}
),

dim_gp_entities as (
    select *
    from {{ ref('dim_gp_entities') }}
),

success_plan_enriched_by_entity as (
    select
        spec.*,
        case
            when lower(spec.success_plan_type) in ('gp', 'embedded payroll') then dge.first_regular_payroll_cycle_generated_at::date
            when lower(spec.success_plan_type) = 'peo' then dle.first_peo_regular_cycle_start_date::date
            else spec.closed_date
        end as actual_go_live_date_corrected,
        -- Compares Initial Expected Go-live to Actual Go-live
        -- For Payroll: Both should be in the same month 
        -- For Core: Actual should be max 35 days after Initial Expected
        case
            when
                lower(spec.success_plan_type) in ('core', 'ic', 'eor', 'cor')
                and spec.expected_first_payroll_start_date is not null
                and actual_go_live_date_corrected is not null
                and actual_go_live_date_corrected <= dateadd(day, 35, spec.expected_first_payroll_start_date)
                then true
            when
                lower(spec.success_plan_type) = 'peo'
                and spec.expected_first_payroll_start_date is not null
                and actual_go_live_date_corrected is not null
                and date_trunc(month, actual_go_live_date_corrected) <= date_trunc(month, spec.expected_first_payroll_start_date)
                then true
            when
                (
                    lower(spec.success_plan_type) = 'gp'
                    or lower(spec.success_plan_type) = 'embedded payroll'
                )
                and spec.expected_first_payroll_start_date is not null
                and actual_go_live_date_corrected is not null
                and dge.first_regular_payroll_cycle_completed_at is not null
                and date_trunc(month, actual_go_live_date_corrected) <= date_trunc(month, spec.expected_first_payroll_start_date)
                then true
            else false
        end as is_completed_on_time,
        -- Compares Current Expected Go-live to Actual Go-live
        -- For Payroll: Both should be in the same month 
        -- For Core: Actual should be max 35 days after Initial Expected
        case
            when
                lower(spec.success_plan_type) in ('core', 'ic', 'eor', 'cor')
                and spec.current_expected_go_live_date is not null
                and actual_go_live_date_corrected is not null
                and actual_go_live_date_corrected <= dateadd(day, 35, spec.current_expected_go_live_date)
                then true
            when
                lower(spec.success_plan_type) = 'peo'
                and spec.current_expected_go_live_date is not null
                and actual_go_live_date_corrected is not null
                and date_trunc(month, actual_go_live_date_corrected) <= date_trunc(month, spec.current_expected_go_live_date)
                then true
            when
                (
                    lower(spec.success_plan_type) = 'gp'
                    or lower(spec.success_plan_type) = 'embedded payroll'
                )
                and spec.current_expected_go_live_date is not null
                and actual_go_live_date_corrected is not null
                and dge.first_regular_payroll_cycle_completed_at is not null
                and date_trunc(month, actual_go_live_date_corrected) <= date_trunc(month, spec.current_expected_go_live_date)
                then true
            else false
        end as is_commitment_delivery,
        datediff(day, spec.active_date, actual_go_live_date_corrected) as days_implementation_completion

    from
        success_plan_enriched_by_contract as spec
        left join dim_legal_entity as dle
            on
                spec.entity_id = dle.legal_entity_id
        left join dim_gp_entities as dge
            on
                spec.entity_id = dge.payroll_legal_entity_id
),

--------------------

final as (
    select
        --IDs
        success_plan.unique_key,
        success_plan.success_plan_id,
        success_plan.gs_creator_id,
        success_plan.sf_owner_id,
        success_plan.gs_owner_id,
        success_plan.pim_id,
        success_plan.gs_manager_id,
        success_plan.success_plan_type_id,
        success_plan.gs_company_id,
        success_plan.organization_id,
        success_plan.sf_account_id,
        success_plan.entity_id,
        success_plan.status_id,
        success_plan.sf_opportunity_id,

        -- Strings
        success_plan.success_plan_name,
        success_plan.success_plan_country,
        success_plan.country_code,
        success_plan.success_plan_location,
        success_plan.location_code,
        success_plan.success_plan_type,
        success_plan.success_plan_status,
        success_plan.current_status,
        success_plan.entity_name,
        success_plan.success_plan_url,
        success_plan.prmpim_email,
        success_plan.prm_1_email,
        success_plan.prm_2_email,
        success_plan.pim_1_email,
        success_plan.pim_2_email,
        success_plan.onboarding_journey,
        success_plan.obm_pulse,
        success_plan.owner_email,
        success_plan.owner_name,
        success_plan.manager_email,
        success_plan.manager_name,
        success_plan.pim_email,
        success_plan.pim_name,
        success_plan.pim_manager_email,
        success_plan.pim_manager_name,
        success_plan.product,
        success_plan.onboarding_project_name,
        success_plan.kickoff_status,
        success_plan.payroll_activation_status,
        success_plan.payroll_discovery_call_status,
        success_plan.onboarding_status,
        success_plan.document_submission_status,
        success_plan.deposit_payment_status,
        success_plan.pay_pro_setup,
        success_plan.review_benefits_requirements,
        success_plan.future_benefits_deduction_alignment,
        success_plan.benefits_deduction_setup_status,
        success_plan.ytdparallel_data_review_status,
        success_plan.state_and_local_registration_status,
        success_plan.deel_training_status,
        success_plan.pim_first_payroll_status,
        success_plan.onboarding_internal_handover_status,
        success_plan.employees_onboarding_status,
        gainsight.current_notes_plain_text,
        gainsight.current_onboarding_delay_reason,
        gainsight.current_onboarding_timeline_update_type,
        success_plan.monday_com_board,

        -- Numbers
        success_plan.sales_expected_total_quantity,
        success_plan.sales_expected_first_pay_cycle_quantity,
        success_plan.employees_onboarded,
        success_plan.sales_price_cpq,
        success_plan.activated_contracts,
        success_plan.initial_mrr_sales,
        success_plan.initial_mrr_obm,
        success_plan.activated_contracts * success_plan.sales_price_cpq as realized_mrr,
        success_plan.days_onboarding_completion,
        success_plan.onboarding_complexity_score,
        success_plan.percent_complete,
        success_plan.days_implementation_completion,

        -- Booleans
        success_plan.is_created,
        success_plan.is_open,
        success_plan.is_due,
        success_plan.is_overdue,
        success_plan.is_cancelled,
        success_plan.is_closed,
        success_plan.is_onboarding_delayed,
        success_plan.is_high_potential_account,
        success_plan.is_completed_on_time,
        success_plan.is_commitment_delivery,

        -- Dates
        success_plan.start_date,
        success_plan.actual_start_date,
        success_plan.due_date,
        success_plan.created_date,
        success_plan.active_date,
        success_plan.cancelled_date,
        success_plan.closed_date,
        success_plan.current_expected_go_live_date,
        success_plan.target_first_payment_date,
        success_plan.expected_first_payroll_start_date,
        success_plan.sales_expected_go_live_date,
        success_plan.latest_commitment_month,
        success_plan.actual_go_live_date_corrected,
        gainsight.gainsight_latest_activity_date,

        -- Timestamps
        success_plan.created_at,
        success_plan.updated_at

    from success_plan_enriched_by_entity as success_plan
        left join gainsight_activity_timeline as gainsight
            on success_plan.success_plan_id = gainsight.success_plan_id
)

select *
from final
