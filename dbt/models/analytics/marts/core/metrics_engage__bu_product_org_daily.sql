-- metrics_engage__bu_product_org_daily.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['daily', 'core']
  )
}}

with final as (
    select
        unique_key,
        reporting_date,
        organization_id,
        business_unit,
        primary_product_code,

        engage_performance_status,
        engage_career_status,
        engage_learning_status,
        engage_survey_status,
        is_deel_engage_enabled,

        -- career
        count_career_paths,
        count_ai_created_career_paths,
        count_ai_created_career_development_plan,
        count_ai_created_career_competencies,
        count_career_frameworks,
        count_career_competencies,
        count_career_career_level_resources,

        -- learning
        count_learning_journeys,
        count_learning_journeys_ai_generated,

        -- performance
        count_performance_feedback_cycles,
        count_performance_goals,

        -- surveys
        count_surveys,
        count_surveys_with_descriptions,
        count_surveys_with_attachments,
        count_survey_submissions,

        -- assignments
        count_total_assignments,
        count_career_assignments,
        count_goal_assignments,
        count_journey_assignments,
        count_survey_assignments,
        count_review_assignments,

        -- misc
        total_active_worker_users_count,
        invoiced_users,
        invoice_month,
        total_seats,
        minimum_seats,
        pricing_plan_fee,
        count_automations

    from {{ ref('int_organization_engage_daily') }}
)

select * from final
