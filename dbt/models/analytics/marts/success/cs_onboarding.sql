-- cs_onboarding.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'customer_success',
    tags = ['daily']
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
        unique_key,
        success_plan_id,
        gs_creator_id,
        sf_owner_id,
        gs_owner_id,
        pim_id,
        gs_manager_id,
        success_plan_type_id,
        gs_company_id,
        organization_id,
        sf_account_id,
        entity_id,
        status_id,
        sf_opportunity_id,

        -- Strings
        success_plan_name,
        success_plan_country,
        country_code,
        success_plan_location,
        location_code,
        success_plan_type,
        success_plan_status,
        current_status,
        entity_name,
        success_plan_url,
        prmpim_email,
        prm_1_email,
        prm_2_email,
        pim_1_email,
        pim_2_email,
        onboarding_journey,
        obm_pulse,
        owner_email,
        owner_name,
        manager_email,
        manager_name,
        pim_email,
        pim_name,
        pim_manager_email,
        pim_manager_name,
        product,
        onboarding_project_name,
        kickoff_status,
        payroll_activation_status,
        payroll_discovery_call_status,
        onboarding_status,
        document_submission_status,
        deposit_payment_status,
        pay_pro_setup,
        review_benefits_requirements,
        future_benefits_deduction_alignment,
        benefits_deduction_setup_status,
        ytdparallel_data_review_status,
        state_and_local_registration_status,
        deel_training_status,
        pim_first_payroll_status,
        onboarding_internal_handover_status,
        employees_onboarding_status,

        -- Numbers
        sales_expected_total_quantity,
        sales_expected_first_pay_cycle_quantity,
        employees_onboarded,
        sales_price_cpq,
        activated_contracts,
        initial_mrr_sales,
        initial_mrr_obm,
        activated_contracts * sales_price_cpq as realized_mrr,
        days_onboarding_completion,
        onboarding_complexity_score,
        percent_complete,
        days_implementation_completion,

        -- Booleans
        is_created,
        is_open,
        is_due,
        is_overdue,
        is_cancelled,
        is_closed,
        is_onboarding_delayed,
        is_high_potential_account,
        is_completed_on_time,
        is_commitment_delivery,

        -- Dates
        start_date,
        actual_start_date,
        due_date,
        created_date,
        active_date,
        cancelled_date,
        closed_date,
        current_expected_go_live_date,
        target_first_payment_date,
        expected_first_payroll_start_date,
        sales_expected_go_live_date,
        latest_commitment_month,
        actual_go_live_date_corrected,

        -- Timestamps
        created_at,
        updated_at

    from success_plan_enriched_by_entity
)

select *
from final
