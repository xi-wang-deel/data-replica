-- dim_deel_engage_cs_onboarding_organizations

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_engage',
    tags = ['hourly'],
    )
}}

with call_to_action as (
    select
        success_plan_id,
        max(closed_date) as closed_date
    from {{ ref('int_gainsight_call_to_action') }}
    group by all
),

success_plan as (
    select
        organization_id,
        success_plan_id,
        onboarding_project_created_date,
        created_at,
        actual_start_date,
        closed_date,
        case
            when success_plan_status = 'Complete' then 1
            when success_plan_status = 'False Handoff' then 2
            when success_plan_status = 'In Progress' then 3
            when success_plan_status = 'Planned' then 4
            when success_plan_status = 'Not Started Yet' then 5
            else 6
        end as status_rank
    from {{ ref('int_gainsight_success_plan') }}
    where
        (contains(lower(success_plan_name), 'engage') and lower(success_plan_type) = 'hris')
        or (lower(onboarding_journey) like '%deel engage%' and success_plan_name is not null)
    -- searching for the latest status of the success plan
    qualify row_number() over (partition by organization_id order by status_rank asc) = 1
),


final as (
    select
        success_plan.organization_id,
        organization.created_at::date as organization_created_step_date,
        success_plan.onboarding_project_created_date as sf_onboarding_date,
        success_plan.created_at::date as project_created_in_gs_date,
        success_plan.actual_start_date as kick_off_call_date,
        least_ignore_nulls(
            hr_config.performance_enabled_at::date,
            hr_config.learning_enabled_at::date,
            hr_config.career_enabled_at::date,
            hr_config.question_bank_enabled_at::date,
            hr_config.surveys_enabled_at::date,
            hr_config.learning_ai_enabled_at::date
        ) as engage_enabled_date,
        call_to_action.closed_date as module_closed_date,
        success_plan.closed_date as onboarding_completed_date,
        datediff(day, organization.created_at::date, success_plan.onboarding_project_created_date) as days_to_sf_onboarding,
        datediff(day, success_plan.onboarding_project_created_date, success_plan.created_at::date) as days_to_project_created_in_gs,
        datediff(day, success_plan.created_at::date, success_plan.actual_start_date) as days_to_kick_off_call,
        datediff(day, success_plan.actual_start_date, engage_enabled_date) as days_to_engage_enabled,
        datediff(day, engage_enabled_date, call_to_action.closed_date) as days_to_module_closed,
        datediff(day, call_to_action.closed_date, success_plan.closed_date) as days_to_onboarding_completed,
        datediff(day, success_plan.onboarding_project_created_date, success_plan.closed_date) as days_spent_in_onboarding
    from success_plan
        left join {{ ref('stg_deel_public__hr_suite_organization_configurations') }} as hr_config
            on success_plan.organization_id = hr_config.organization_id
        left join {{ ref('base_organization') }} as organization
            on success_plan.organization_id = organization.organization_id
        left join call_to_action
            on success_plan.success_plan_id = call_to_action.success_plan_id
)

select * from final
