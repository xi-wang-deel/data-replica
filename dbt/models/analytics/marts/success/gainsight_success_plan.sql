-- gainsight_success_plan.sql

{{
  config(
    materialized = 'view',
    schema = 'customer_success',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['gainsight']
  )
}}

with success_plan as (
    select *
    from {{ ref('int_gainsight_success_plan') }}
),

final as (
    select
        -- IDs
        success_plan_id,
        sf_owner_id,
        organization_id,
        entity_id,

        -- Strings
        success_plan_name,
        success_plan_country,
        success_plan_type,
        success_plan_status,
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
        mutual_action_plan,
        gp_discovery_link,
        mass_termination_tracker,
        us_payroll_onboarding_checklist_tracker,
        pim_implementation_type,
        client_integrations_list,
        entity_services_required_for_onboarding,
        payment_method,
        onboarding_project_name,

        -- Numbers
        days_obm_assigned_to_in_progress,
        target_gld_delta,
        days_onboarding_closure,
        expected_total_mass_termination_contracts,
        objective_closed_won,
        objective_open,
        objective_closed_lost,
        objective_total,
        task_open,
        task_closed,
        sales_expected_first_pay_cycle_quantity_eor,
        sales_expected_total_quantity_eor,
        obm_expected_first_pay_cycle_quantity_eor,
        sales_price_cpq_eor,
        sales_expected_first_pay_cycle_quantity_ic,
        sales_expected_total_quantity_ic,
        obm_expected_first_pay_cycle_quantity_ic,
        sales_price_cpq_ic,
        sales_expected_first_pay_cycle_quantity_cor,
        sales_expected_total_quantity_cor,
        obm_expected_first_pay_cycle_quantity_cor,
        sales_price_cpq_cor,
        sales_expected_first_pay_cycle_quantity,
        sales_expected_total_quantity,
        obm_expected_first_pay_cycle_quantity,
        price,

        -- Booleans
        is_created,
        is_open,
        is_cancelled,
        is_closed,
        is_high_potential_account,
        has_target_gld_delta,
        has_payroll_parallel_run,
        has_payroll_gl_configurations,
        is_benefit_included,

        -- Dates
        created_date,
        cancelled_date,
        closed_date,
        target_first_payment_date,
        of_expected_go_live_date,
        current_expected_go_live_date,
        target_go_live_date,
        target_start_date,

        -- Timestamps
        created_at,
        updated_at

    from success_plan
)

select *
from final
