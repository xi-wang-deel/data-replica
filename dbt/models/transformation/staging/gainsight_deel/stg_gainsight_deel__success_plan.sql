-- stg_gainsight_deel__success_plan.sql

{{
  config(
    materialized = 'view',
    schema = 'gainsight_deel',
    tags = ['gainsight']
  )
}}

with final as (
    select
        -- IDs
        gsid as success_plan_id,
        created_by_id as gs_creator_id,
        owner_id as gs_owner_id,
        payroll_implementation_manager_gc as pim_id,
        success_plan_type_id,
        company_id as gs_company_id,
        case
            -- keep only values that are all digits (no letters, no scientific notation)
            when regexp_like(coalesce(nullif(entity_id_gc::text, '0'), nullif(vitaly_entity_id_gc, '')), '^[0-9]+$')
                then coalesce(nullif(entity_id_gc::text, '0'), nullif(vitaly_entity_id_gc, ''))
            else null
        end as entity_id,
        relationship_id,
        status_id,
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
        location_gc as success_plan_location,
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
        kickoff_status_gc as kickoff_status,
        payroll_activation_status_gc as payroll_activation_status,
        payroll_discovery_call_status_gc as payroll_discovery_call_status,
        -- to be reviewed (not sure if this is the right field for "EE Onboarding Status")
        onboarding_status_2_gc as onboarding_status,
        document_submission_status_gc as document_submission_status,
        deposit_status_gc as deposit_payment_status,
        pay_pro_setup_gc as pay_pro_setup,
        review_benefits_requirements_gc as review_benefits_requirements,
        future_benefits_deduction_alignment_gc as future_benefits_deduction_alignment,
        benefits_deduction_setup_status_gc as benefits_deduction_setup_status,
        ytdparallel_data_review_status_gc as ytdparallel_data_review_status,
        state_and_local_registration_status_gc as state_and_local_registration_status,
        deel_training_status_gc as deel_training_status,
        pim_first_payroll_status_gc as pim_first_payroll_status,
        onboarding_internal_handover_status_gc as onboarding_internal_handover_status,
        obtain_employee_register_gc as employees_onboarding_status,
        monday_com_board_gc as monday_com_board,

        -- Numbers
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
        -- These can be added to the loop above
        of_gp_gc as obm_expected_first_pay_cycle_quantity_gp,
        of_eors_gc as obm_expected_first_pay_cycle_quantity_eor,
        coalesce(of_hris_gc, expected_total_hris_first_pay_cycle_gc) as obm_expected_first_pay_cycle_quantity_hris,
        of_ics_gc as obm_expected_first_pay_cycle_quantity_ic,
        of_shield_gc as obm_expected_first_pay_cycle_quantity_shield,
        of_peo_gc as obm_expected_first_pay_cycle_quantity_peo,
        of_usp_gc as obm_expected_first_pay_cycle_quantity_usp,
        gp_sales_price_cpq_gc as sales_price_cpq_gp,
        eor_sales_price_cpq_gc as sales_price_cpq_eor,
        hris_sales_price_cpq_gc as sales_price_cpq_hris,
        ic_sales_price_cpq_gc as sales_price_cpq_ic,
        shield_sales_price_cpq_gc as sales_price_cpq_shield,
        peo_sales_price_cpq_gc as sales_price_cpq_peo,
        usp_sales_price_cpq_gc as sales_price_cpq_usp,
        --
        expected_mrr_gc as initial_mrr_sales,
        onboarding_complexity_score_gc as onboarding_complexity_score,
        case
            when active_date::date <= created_date::date
                then null
            else datediff(day, created_date::date, active_date::date)
        end as days_obm_assigned_to_in_progress,
        case
            when target_go_live_date_gc::date <= expected_first_payroll_start_date_gc::date
                then 0
            else datediff(day, expected_first_payroll_start_date_gc::date, target_go_live_date_gc::date)
        end as target_gld_delta,
        case
            when closed_date::date <= active_date::date
                then null
            else datediff(day, active_date::date, closed_date::date)
        end as days_onboarding_closure,
        expected_total_mass_termination_contracts_gc as expected_total_mass_termination_contracts,
        closed_won_objective_count as objective_closed_won,
        open_objective_count as objective_open,
        closed_lost_objective_count as objective_closed_lost,
        total_objective_count as objective_total,
        open_task_count as task_open,
        closed_task_count as task_closed,
        complexity_index_gc as complexity_index,
        count_parallel_runs_gc as count_parallel_runs,

        -- Booleans
        created_date::date = current_date() as is_created,
        closed_date >= current_date() or closed_date is null as is_open,
        closed_date <= current_date() as is_closed,
        target_go_live_date_gc::date > expected_first_payroll_start_date_gc::date as has_target_gld_delta,
        rapid_implementation_gc as is_rapid_implementation,
        payroll_parallel_run_gc as has_payroll_parallel_run,
        payroll_gl_configurations_gc as has_payroll_gl_configurations,
        benefits_included_gc as is_benefit_included,

        -- Dates
        actual_start_date_gc::date as actual_start_date,
        created_date::date as created_date,
        active_date::date as active_date,
        closed_date::date as closed_date,
        due_date::date as due_date,
        target_first_payment_date_gc::date as target_first_payment_date,
        expected_first_payroll_start_date_gc::date as of_expected_go_live_date,
        coalesce(actual_go_live_date_gc::date, expected_first_payroll_start_date_gc::date) as current_expected_go_live_date,
        coalesce(target_go_live_date_gc::date, expected_first_payroll_start_date_gc::date) as target_go_live_date,
        onboarding_project_created_date_gc::date as onboarding_project_created_date,
        target_start_date_gc as target_start_date,

        -- Timestamps
        created_date as created_at,
        modified_date as updated_at,
        _fivetran_synced

    from {{ ref('base_gainsight_deel__success_plan') }} -- we utilize a base file here to join to API Deletion data
    where _fivetran_deleted = false
)

select *
from final
