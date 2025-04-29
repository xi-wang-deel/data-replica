-- int_gainsight_success_plan_history.sql

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['bi_daily']
  )
}}

with success_plan_history as (
    select
        -- IDs
        unique_key,
        gsid as success_plan_id,
        created_by_id as gs_creator_id,
        owner_id as gs_owner_id,
        payroll_implementation_manager_gc as pim_id,
        success_plan_type_id,
        company_id as gs_company_id,
        relationship_id,
        status_id,
        case -- remove manual inputs that do not match the correct format of entity_id, e.g. 'not available yet' or 'no.av'
            when regexp_like(coalesce(nullif(entity_id_gc::text, 0), nullif(vitaly_entity_id_gc, '')), '.*[0-9].*')
                then coalesce(nullif(entity_id_gc::text, 0), nullif(vitaly_entity_id_gc, ''))
        end as entity_id,
        sfdc_opportunity_id_gc as sf_opportunity_id,
        shield_opportunity_line_item_id_gc as cor_opportunity_line_item_id,
        eor_opportunity_line_item_id_gc as eor_opportunity_line_item_id,
        gp_opportunity_line_item_id_gc as gp_opportunity_line_item_id,
        ic_opportunity_line_item_id_gc as ic_opportunity_line_item_id,
        peo_opportunity_line_item_id_gc as peo_opportunity_line_item_id,
        usp_opportunity_line_item_id_gc as usp_opportunity_line_item_id,
        onboarding_project_id_gc as onboarding_project_id,

        -- Strings
        name as success_plan_name,
        country_gc as success_plan_country, -- only applicable for GP products
        nullif(entity_name_gc, '') as entity_name,
        'https://deel.eu.gainsightcloud.com/v1/ui/successplan#/single/details/' || success_plan_id as success_plan_url,
        prmpim_email_gc as prmpim_email,
        prm_1_email_gc as prm_1_email,
        prm_2_email_gc as prm_2_email,
        pim_1_email_gc as pim_1_email,
        pim_2_email_gc as pim_2_email,
        onboarding_journey_gc as onboarding_journey,
        obm_pulse_gc as obm_pulse,
        mutual_action_plan_gc as mutual_action_plan,
        gp_discovery_link_gc as gp_discovery_link,
        mass_termination_tracker_gc as mass_termination_tracker,
        us_payroll_onboarding_checklist_tracker_gc as us_payroll_onboarding_checklist_tracker,
        pim_implementation_type_gc as pim_implementation_type,
        integrations_gc as client_integrations_list,
        entity_services_requred_gc as entity_services_required_for_onboarding,
        pay_by_deel_vs_self_gc as payment_method,
        onboarding_project_name_new_gc as onboarding_project_name,

        -- Numbers
        closed_won_objective_count as objective_closed_won,
        open_objective_count as objective_open,
        closed_lost_objective_count as objective_closed_lost,
        total_objective_count as objective_total,
        open_task_count as task_open,
        closed_task_count as task_closed,

        {% set product = {
            "gp" : "gp",
            "eors" : "eor",
            "hris" : "hris",
            "ics" : "ic",
            "shield" : "shield",
            "peo" : "peo",
            "usp" : "usp"
        }
        %}

        {% for (key, value) in product.items() %}

            expected_total_{{ key }}_sales_gc as sales_expected_total_quantity_{{ value }},
            expected_{{ key }}_first_pay_cycle_sales_gc as sales_expected_first_pay_cycle_quantity_{{ value }},

        {% endfor %}
        expected_total_mass_termination_contracts_gc as expected_total_mass_termination_contracts,
        of_gp_gc as employees_onboarded_gp,
        of_eors_gc as employees_onboarded_eor,
        coalesce(of_hris_gc, expected_total_hris_first_pay_cycle_gc) as employees_onboarded_hris,
        of_ics_gc as employees_onboarded_ic,
        of_shield_gc as employees_onboarded_shield,
        of_peo_gc as employees_onboarded_peo,
        of_usp_gc as employees_onboarded_usp,
        gp_sales_price_cpq_gc as sales_price_cpq_gp,
        eor_sales_price_cpq_gc as sales_price_cpq_eor,
        hris_sales_price_cpq_gc as sales_price_cpq_hris,
        ic_sales_price_cpq_gc as sales_price_cpq_ic,
        shield_sales_price_cpq_gc as sales_price_cpq_shield,
        peo_sales_price_cpq_gc as sales_price_cpq_peo,
        usp_sales_price_cpq_gc as sales_price_cpq_usp,
        percent_complete / 100.0 as percent_complete,
        datediff(day, created_date::date, actual_start_date_gc::date) as days_obm_assigned_to_in_progress,
        datediff(day, expected_first_payroll_start_date_gc::date, actual_go_live_date_gc::date) as days_onboarding_extended,
        datediff(days, actual_start_date_gc::date, closed_date::date) as days_onboarding_closure,
        onboarding_complexity_score_gc as onboarding_complexity_score,
        datediff(days, created_date::date, partition_date) as days_since_success_plan_creation,

        -- Booleans
        created_date::date = partition_date as is_created,
        closed_date >= partition_date or closed_date is null as is_open,
        due_date::date = partition_date and closed_date is null as is_due,
        due_date::date < partition_date and closed_date is null as is_overdue,
        closed_date <= partition_date as is_closed,
        actual_go_live_date_gc::date > expected_first_payroll_start_date_gc::date as is_onboarding_extended,
        payroll_parallel_run_gc as has_payroll_parallel_run,
        payroll_gl_configurations_gc as has_payroll_gl_configurations,
        benefits_included_gc as is_benefit_included,

        -- Dates
        start_date::date as start_date,
        actual_start_date_gc::date as actual_start_date,
        due_date::date as due_date,
        created_date::date as created_date,
        closed_date::date as closed_date,
        actual_go_live_date_gc::date as current_expected_go_live_date,
        target_first_payment_date_gc::date as target_first_payment_date,
        expected_first_payroll_start_date_gc::date as expected_first_payroll_start_date,
        onboarding_project_created_date_gc::date as onboarding_project_created_date,
        target_start_date_gc as target_start_date,
        partition_date,

        -- Timestamps
        created_date as created_at,
        modified_date as updated_at

    from {{ ref('stg_gainsight_deel__success_plan_history') }}
),

success_plan_picklist as (
    select *
    from {{ ref('stg_gainsight_deel__da_picklist') }}
    where category like 'success_plan_%'
),

gs_user as (
    select
        gs_user_id,
        sf_user_id,
        gs_manager_id,
        name,
        email as user_email
    from {{ ref('stg_gainsight_deel__user') }}
),

gs_company as (
    select
        gs_company_id,
        sf_account_id,
        organization_id
    from {{ ref('stg_gainsight_deel__company') }}
),

sf_account as (
    select
        account_id,
        is_high_potential_account
    from {{ ref('stg_salesforce_deel__accounts') }}
),

countries as (
    select
        name,
        alpha_2 as country_code
    from {{ ref('stg_seeds_countries') }}
),

final as (
    select
        -- IDs
        success_plan.unique_key,
        success_plan.success_plan_id,
        success_plan.gs_creator_id,
        success_plan.gs_owner_id,
        success_plan.pim_id,
        gs_user.sf_user_id as sf_owner_id,
        gs_user.gs_manager_id,
        success_plan.success_plan_type_id,
        success_plan.gs_company_id,
        gs_company.organization_id,
        gs_company.sf_account_id,
        success_plan.entity_id,
        success_plan.relationship_id,
        success_plan.status_id,
        success_plan.sf_opportunity_id,
        success_plan.cor_opportunity_line_item_id,
        success_plan.eor_opportunity_line_item_id,
        success_plan.gp_opportunity_line_item_id,
        success_plan.ic_opportunity_line_item_id,
        success_plan.peo_opportunity_line_item_id,
        success_plan.usp_opportunity_line_item_id,
        success_plan.onboarding_project_id,

        -- Strings
        success_plan.success_plan_name,
        success_plan.success_plan_country,
        countries.country_code,
        success_plan_type.picklist_name as success_plan_type,
        success_plan_status.picklist_name as success_plan_status,
        success_plan.entity_name,
        success_plan.success_plan_url,
        success_plan.prmpim_email,
        success_plan.prm_1_email,
        success_plan.prm_2_email,
        success_plan.pim_1_email,
        success_plan.pim_2_email,
        success_plan.onboarding_journey,
        success_plan.obm_pulse,
        success_plan.onboarding_project_created_date,
        gs_user.user_email as owner_email,
        gs_user.name as owner_name,
        gs_manager.user_email as manager_email,
        gs_manager.name as manager_name,
        pim.user_email as pim_email,
        pim.name as pim_name,
        pim_manager.user_email as pim_manager_email,
        pim_manager.name as pim_manager_name,
        success_plan.mutual_action_plan,
        success_plan.gp_discovery_link,
        success_plan.mass_termination_tracker,
        success_plan.us_payroll_onboarding_checklist_tracker,
        success_plan.pim_implementation_type,
        success_plan.client_integrations_list,
        success_plan.entity_services_required_for_onboarding,
        success_plan.payment_method,
        success_plan.onboarding_project_name,

        -- Numbers
        success_plan.objective_closed_won,
        success_plan.objective_open,
        success_plan.objective_closed_lost,
        success_plan.objective_total,
        success_plan.task_open,
        success_plan.task_closed,
        success_plan.percent_complete,

        {% set product = ["gp", "eor", "hris", "ic", "shield", "peo", "usp"] %}
        {% for field in product %}

            success_plan.employees_onboarded_{{ field }},
            success_plan.sales_expected_total_quantity_{{ field }},
            success_plan.sales_price_cpq_{{ field }},
            success_plan.sales_expected_first_pay_cycle_quantity_{{ field }},

        {% endfor %}

        success_plan.days_obm_assigned_to_in_progress,
        success_plan.days_onboarding_extended,
        success_plan.days_onboarding_closure,
        success_plan.onboarding_complexity_score,
        success_plan.days_since_success_plan_creation,
        success_plan.expected_total_mass_termination_contracts,

        -- Booleans
        success_plan.is_created,
        success_plan.is_open,
        success_plan.is_due,
        success_plan.is_overdue,
        success_plan_status = 'Cancelled' as is_cancelled,
        success_plan.is_closed,
        success_plan.is_onboarding_extended,
        sf_account.is_high_potential_account,
        success_plan.has_payroll_parallel_run,
        success_plan.has_payroll_gl_configurations,
        success_plan.is_benefit_included,

        -- Dates
        success_plan.start_date,
        success_plan.actual_start_date,
        success_plan.due_date,
        success_plan.created_date,
        success_plan.closed_date,
        success_plan.current_expected_go_live_date,
        success_plan.target_first_payment_date,
        success_plan.expected_first_payroll_start_date,
        success_plan.target_start_date,
        success_plan.partition_date,

        -- Timestamps
        success_plan.created_at,
        success_plan.updated_at

    from
        success_plan_history as success_plan
        left join success_plan_picklist as success_plan_status
            on success_plan.status_id = success_plan_status.picklist_id
        left join success_plan_picklist as success_plan_type
            on success_plan.success_plan_type_id = success_plan_type.picklist_id
        left join gs_user as gs_user
            on success_plan.gs_owner_id = gs_user.gs_user_id
        left join gs_company as gs_company
            on success_plan.gs_company_id = gs_company.gs_company_id
        left join gs_user as gs_manager
            on gs_user.gs_manager_id = gs_manager.gs_user_id
        left join countries as countries
            on success_plan.success_plan_country = countries.name
        left join sf_account as sf_account
            on gs_company.sf_account_id = sf_account.account_id
        left join gs_user as pim
            on success_plan.pim_id = pim.gs_user_id
        left join gs_user as pim_manager
            on pim.gs_manager_id = pim_manager.gs_user_id
)

select *
from final
