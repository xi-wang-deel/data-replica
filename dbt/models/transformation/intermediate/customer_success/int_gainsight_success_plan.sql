-- int_gainsight_success_plan.sql

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['gainsight']
  )
}}

{% set mapping = {
    "uk": "gb",
    "cote d'ivoire": "côte d'ivoire",
    "cote divoire": "côte d'ivoire",
    "ivory coast": "côte d'ivoire",
    "united emirates": "united arab emirates",
    "uae": "united arab emirates",
    "philipines": "philippines",
    "swiden": "sweden"
} %}

{% set country_fields = ['success_plan_location', 'success_plan_country'] %}

with success_plan as (
    select
        *,
        {% for field in country_fields %}
            case
                {% for incorrect, correct in mapping.items() %}
                    when lower({{ field }}) = '{{ incorrect.replace("'", "''") }}' then '{{ correct.replace("'", "''") }}'
                {% endfor %}
                else lower(trim(split_part({{ field }}, ',', 1)))
            end as {{ field }}_fixed{% if not loop.last %}, {% endif %}
        {% endfor %}
    from {{ ref('stg_gainsight_deel__success_plan') }}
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
        is_high_potential_account,
        account_company_size_segment
    from {{ ref('stg_salesforce_deel__accounts') }}
),

onboarding_cancellation_milestone as ( -- CS uses milestones to captures success plan status changes as an activity
    select
        gs_company_id,
        context_id as relationship_id,
        activity_date as onboarding_cancelled_activity_date
    from {{ ref('stg_gainsight_deel__activity_timeline') }}
    where milestone_type_name = 'Onboarding Cancelled'
    qualify row_number() over (partition by gs_company_id, context_id order by created_at desc nulls last) = 1 -- utilize a qualify as this change of status can happen multiple times per success plan
),

call_to_action_latest as ( -- for each success plan get the latest non completed call to action i.e. objective
    select distinct
        success_plan_id,
        due_date,
        cta_name
    from {{ ref('int_gainsight_call_to_action') }}
    where cta_status in ('Work In Progress', 'New')
    qualify row_number() over (partition by success_plan_id order by due_date, cta_name) = 1
),

countries as (
    select
        name,
        lower(trim(name)) as lower_name,
        lower(trim(webflow_name)) as webflow_name,
        lower(trim(official_name)) as official_name,
        alpha_2 as country_code
    from {{ ref('stg_seeds_countries') }}
),

sp_history as (
    select
        success_plan_id,
        max(date_trunc('month', current_expected_go_live_date)) as latest_commitment_month

    from {{ ref('int_gainsight_success_plan_history') }}

    where
        day(partition_date) = 1 -- only consider cases when the reporting date is the 1st of the month (Monthly Commitment Cohort Scope)
        and partition_date <= date_trunc('month', current_expected_go_live_date)
        and lower(success_plan_status) in ('in progress', 'not started yet', 'not started yet old', 'planned', 'planned old')

    group by all
),

onboarding_project as (
    select
        onboarding_project_id,
        onboarding_assignment_timestamp

    from {{ ref('stg_salesforce_deel__onboarding_project') }}
),

opportunities as (
    select
        opportunity_id,
        opportunity_owner_segment

    from {{ ref('int_salesforce_opportunities') }}
),

final as (
    select
        -- IDs
        success_plan.success_plan_id,
        success_plan.gs_creator_id,
        gs_user.sf_user_id as sf_owner_id,
        success_plan.gs_owner_id,
        success_plan.pim_id,
        gs_user.gs_manager_id,
        success_plan.success_plan_type_id,
        success_plan.gs_company_id,
        gs_company.organization_id,
        gs_company.sf_account_id,
        success_plan.entity_id,
        success_plan.relationship_id,
        success_plan.status_id,
        success_plan.sf_opportunity_id,
        success_plan.sf_opportunity_line_item_id,
        success_plan.onboarding_project_id,

        -- Strings
        success_plan.success_plan_name,
        success_plan.success_plan_country,
        success_plan_country_code.country_code,
        success_plan.success_plan_location,
        success_plan_location_code.country_code as location_code,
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
        success_plan.monday_com_board,
        success_plan.deel_entity_type,
        iff(
            o.opportunity_owner_segment is null
            or o.opportunity_owner_segment = 'no_segment_attributed',
            sf_account.account_company_size_segment,
            o.opportunity_owner_segment
        ) as opportunity_owner_segment,

        -- Numeric --
        success_plan.initial_mrr_sales,
        success_plan.onboarding_complexity_score,
        datediff(hour, op.onboarding_assignment_timestamp, success_plan.created_at) as hours_system_sync,
        success_plan.days_obm_assigned_to_in_progress,
        success_plan.target_gld_delta,
        success_plan.days_onboarding_closure,
        success_plan.days_created_to_target_gld,
        success_plan.days_active_to_target_gld,
        success_plan.expected_total_mass_termination_contracts,
        success_plan.objective_closed_won,
        success_plan.objective_open,
        success_plan.objective_closed_lost,
        success_plan.objective_total,
        success_plan.task_open,
        success_plan.task_closed,
        success_plan.complexity_index,
        success_plan.count_parallel_runs,
        success_plan.sales_expected_first_pay_cycle_quantity_eor,
        success_plan.sales_expected_total_quantity_eor,
        success_plan.obm_expected_first_pay_cycle_quantity_eor,
        success_plan.sales_price_cpq_eor,
        success_plan.sales_expected_first_pay_cycle_quantity_ic,
        success_plan.sales_expected_total_quantity_ic,
        success_plan.obm_expected_first_pay_cycle_quantity_ic,
        success_plan.sales_price_cpq_ic,
        success_plan.sales_expected_first_pay_cycle_quantity_cor,
        success_plan.sales_expected_total_quantity_cor,
        success_plan.obm_expected_first_pay_cycle_quantity_cor,
        success_plan.sales_price_cpq_cor,
        success_plan.sales_expected_first_pay_cycle_quantity,
        success_plan.sales_expected_total_quantity,
        success_plan.obm_expected_first_pay_cycle_quantity,
        success_plan.price,

        -- Booleans
        success_plan.is_created,
        success_plan.is_open,
        success_plan_status = 'Cancelled' as is_cancelled,
        success_plan.is_closed,
        sf_account.is_high_potential_account,
        success_plan.has_target_gld_delta,
        success_plan.is_rapid_implementation,
        success_plan.has_payroll_parallel_run,
        success_plan.has_payroll_gl_configurations,
        success_plan.is_benefit_included,

        -- Dates
        success_plan.actual_start_date,
        success_plan.created_date,
        success_plan.active_date,
        success_plan.due_date,
        -- we began tracking these events at a given point, use a coalesce to backfill with closed_date
        iff(
            is_cancelled = true,
            coalesce(ocm.onboarding_cancelled_activity_date, success_plan.closed_date),
            null
        ) as cancelled_date,
        success_plan.closed_date,
        success_plan.target_first_payment_date,
        success_plan.of_expected_go_live_date,
        success_plan.current_expected_go_live_date,
        success_plan.target_go_live_date,
        success_plan.onboarding_project_created_date,
        success_plan.target_start_date,
        sph.latest_commitment_month,

        -- Timestamps
        success_plan.created_at,
        success_plan.updated_at,
        success_plan._fivetran_synced,
        op.onboarding_assignment_timestamp

    from
        success_plan
        left join success_plan_picklist as success_plan_status
            on success_plan.status_id = success_plan_status.picklist_id
        left join success_plan_picklist as success_plan_type
            on success_plan.success_plan_type_id = success_plan_type.picklist_id
        left join call_to_action_latest as call_to_action
            on success_plan.success_plan_id = call_to_action.success_plan_id
        left join gs_user as gs_user
            on success_plan.gs_owner_id = gs_user.gs_user_id
        left join gs_company as gs_company
            on success_plan.gs_company_id = gs_company.gs_company_id
        left join onboarding_cancellation_milestone as ocm
            on success_plan.relationship_id = ocm.relationship_id
        left join gs_user as gs_manager
            on gs_user.gs_manager_id = gs_manager.gs_user_id
        {% for field in country_fields %}
            left join countries as {{ field }}_code
                on
                    success_plan.{{ field }}_fixed in
                    (
                        {{ field }}_code.webflow_name, {{ field }}_code.lower_name,
                        {{ field }}_code.official_name, lower({{ field }}_code.country_code)
                    )
        {% endfor %}
        left join sp_history as sph
            on success_plan.success_plan_id = sph.success_plan_id
        left join sf_account as sf_account
            on gs_company.sf_account_id = sf_account.account_id
        left join gs_user as pim
            on success_plan.pim_id = pim.gs_user_id
        left join gs_user as pim_manager
            on pim.gs_manager_id = pim_manager.gs_user_id
        left join onboarding_project as op
            on success_plan.onboarding_project_id = op.onboarding_project_id
        left join opportunities as o
            on success_plan.sf_opportunity_id = o.opportunity_id
)

select *
from final
