-- gainsight_success_plan_history.sql

{{
  config(
    materialized = 'view',
    schema = 'customer_success',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['daily']
  )
}}

with success_plan as (
    select *

    from {{ ref('int_gainsight_success_plan_history') }}
),

final as (
    select
        -- IDs
        unique_key,
        success_plan_id,
        entity_id,
        sf_owner_id,
        organization_id,

        -- Strings
        success_plan_name,
        success_plan_country,
        country_code,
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
        mutual_action_plan,
        gp_discovery_link,
        mass_termination_tracker,
        us_payroll_onboarding_checklist_tracker,
        pim_implementation_type,
        client_integrations_list,
        entity_services_required_for_onboarding,
        payment_method,
        onboarding_project_name,
        owner_email,
        owner_name,
        manager_email,
        manager_name,

        -- Numbers
        objective_closed_won,
        objective_open,
        objective_closed_lost,
        objective_total,
        task_open,
        task_closed,
        expected_total_mass_termination_contracts,
        days_obm_assigned_to_in_progress,
        target_gld_delta,
        days_onboarding_closure,
        onboarding_complexity_score,
        days_since_success_plan_creation,
        sales_expected_first_pay_cycle_quantity_eor,
        sales_expected_total_quantity_eor,
        obm_expected_first_pay_cycle_eor,
        sales_price_cpq_eor,
        sales_expected_first_pay_cycle_quantity_ic,
        sales_expected_total_quantity_ic,
        obm_expected_first_pay_cycle_ic,
        sales_price_cpq_ic,
        sales_expected_first_pay_cycle_quantity_cor,
        sales_expected_total_quantity_cor,
        obm_expected_first_pay_cycle_cor,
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
        has_target_gld_delta,
        has_payroll_parallel_run,
        has_payroll_gl_configurations,
        is_benefit_included,
        is_high_potential_account,

        -- Dates
        created_date,
        closed_date,
        of_expected_go_live_date,
        current_expected_go_live_date,
        target_go_live_date,
        target_first_payment_date,
        onboarding_project_created_date,
        target_start_date,
        partition_date,

        -- Timestamps
        created_at,
        updated_at

    from success_plan
)

select *
from final
