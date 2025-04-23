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
        mutual_action_plan,
        gp_discovery_link,
        mass_termination_tracker,
        us_payroll_onboarding_checklist_tracker,
        pim_implementation_type,
        client_integrations_list,
        entity_services_required_for_onboarding,
        payment_method,
        onboarding_journey,
        obm_pulse,
        owner_email,
        owner_name,
        manager_email,
        manager_name,
        onboarding_project_name,

        -- Numbers
        objective_closed_won,
        objective_open,
        objective_closed_lost,
        objective_total,
        task_open,
        task_closed,
        percent_complete,
        days_obm_assigned_to_in_progress,
        days_onboarding_extended,
        days_onboarding_closure,
        onboarding_complexity_score,
        days_since_success_plan_creation,
        expected_total_mass_termination_contracts,

        {% set product = ["gp", "eor", "hris", "ic", "shield", "peo", "usp"] %}
        {% for field in product %}

            employees_onboarded_{{ field }},
            sales_expected_total_quantity_{{ field }},
            sales_price_cpq_{{ field }},
            sales_expected_first_pay_cycle_quantity_{{ field }},

        {% endfor %}
        /*
         * The above iterates over a list of product codes and dynamically generates multiple field names
         * for each product, appending the product code to the base names.
         */

        -- Booleans
        is_created,
        is_open,
        is_due,
        is_overdue,
        is_cancelled,
        is_closed,
        is_onboarding_extended,
        has_payroll_parallel_run,
        has_payroll_gl_configurations,
        is_benefit_included,
        is_high_potential_account,

        -- Dates
        start_date,
        due_date,
        created_date,
        closed_date,
        current_expected_go_live_date,
        target_start_date,
        target_first_payment_date,
        expected_first_payroll_start_date,
        onboarding_project_created_date,
        partition_date,

        -- Timestamps
        created_at,
        updated_at

    from success_plan
)

select *
from final
