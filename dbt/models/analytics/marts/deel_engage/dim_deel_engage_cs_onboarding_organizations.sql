-- dim_deel_engage_cs_onboarding_organizations

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['hourly', 'engage'],
    )
}}

with gs_module_closed_date as (
    select
        success_plan_id,
        min(closed_date) as closed_date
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
        is_closed,
        success_plan_status
    from {{ ref('int_gainsight_success_plan') }}
    where
        (contains(lower(success_plan_name), 'engage') and lower(success_plan_type) = 'hris')
        or (lower(onboarding_journey) like '%deel engage%' and success_plan_name is not null)
    qualify
        row_number()
            over (
                -- ranking by success_plan_status to get the latest status
                partition by organization_id
                order by decode(success_plan_status, 'Complete', 1, 'False Handoff', 2, 'In Progress', 3, 'Planned', 4, 'Not Started Yet', 5, 6)
            )
        = 1
),

success_plan_data as (
    select
        success_plan.organization_id,
        success_plan.onboarding_project_created_date,
        success_plan.created_at::date as project_created_in_gs_date,
        success_plan.actual_start_date,
        success_plan.closed_date,
        hr_config.performance_enabled_at::date as performance_enabled_date,
        hr_config.learning_enabled_at::date as learning_enabled_date,
        hr_config.career_enabled_at::date as career_enabled_date,
        hr_config.question_bank_enabled_at::date as question_bank_enabled_date,
        hr_config.surveys_enabled_at::date as surveys_enabled_date,
        hr_config.learning_ai_enabled_at::date as learning_ai_enabled_date,
        organization.created_at::date as organization_created_step_date,
        gs_module_closed_date.closed_date as module_closed_date
    from success_plan
        left join {{ ref('stg_deel_public__hr_suite_organization_configurations') }} as hr_config
            on success_plan.organization_id = hr_config.organization_id
        left join {{ ref('base_organization') }} as organization
            on success_plan.organization_id = organization.organization_id
        left join gs_module_closed_date
            on success_plan.success_plan_id = gs_module_closed_date.success_plan_id
),

union_cte as (
    select
        organization_id,
        'organization_created' as onboarding_step,
        organization_created_step_date as onboarding_step_completed_date
    from success_plan_data

    union all

    select
        organization_id,
        'sf_onboarded' as onboarding_step,
        onboarding_project_created_date as onboarding_step_completed_date
    from success_plan_data

    union all

    select
        organization_id,
        'project_created_in_gs' as onboarding_step,
        project_created_in_gs_date as onboarding_step_completed_date
    from success_plan_data

    union all

    select
        spd.organization_id,
        'success_handoff' as onboarding_step,
        cta.closed_date as onboarding_step_completed_date
    from {{ ref('int_gainsight_call_to_action') }} as cta
        inner join success_plan as spd
            on cta.success_plan_id = spd.success_plan_id
    where lower(cta.cta_name) like '%success handoff%' and spd.is_closed

    union all

    select
        organization_id,
        'kick_off_call' as onboarding_step,
        actual_start_date as onboarding_step_completed_date
    from success_plan_data

    union all

    select
        organization_id,
        'engage_enabled' as onboarding_step,
        least_ignore_nulls(
            performance_enabled_date,
            learning_enabled_date,
            career_enabled_date,
            question_bank_enabled_date,
            surveys_enabled_date,
            learning_ai_enabled_date
        ) as onboarding_step_completed_date
    from success_plan_data

    union all

    select
        organization_id,
        'module_closed' as onboarding_step,
        module_closed_date as onboarding_step_completed_date
    from success_plan_data

    union all

    select
        organization_id,
        'onboarding_completed' as onboarding_step,
        closed_date as onboarding_step_completed_date
    from success_plan_data

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'onboarding_step']) }} as unique_key,
        organization_id,
        onboarding_step,
        onboarding_step_completed_date,
        lag(onboarding_step_completed_date)
            over (partition by organization_id order by onboarding_step_completed_date)
            as previous_onboarding_step_completed_date,
        coalesce(datediff(day, previous_onboarding_step_completed_date, onboarding_step_completed_date), 0) as days_spent_in_step,
        first_value(
            case
                when onboarding_step = 'project_created_in_gs'
                    then onboarding_step_completed_date
            end ignore nulls
        ) over (
            partition by organization_id
            order by onboarding_step_completed_date
        ) as start_of_onboarding_date
    from union_cte
    where onboarding_step_completed_date is not null

)

select *
from final
