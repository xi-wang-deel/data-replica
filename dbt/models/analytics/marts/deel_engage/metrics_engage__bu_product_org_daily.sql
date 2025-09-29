-- metrics_engage__bu_product_org_daily.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    unique_key = 'unique_key',
    tags = ['daily', 'engage']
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
        had_deel_engage_temporary_activation,

        -- career
        count_career_paths,
        count_users_created_career_paths,
        count_ai_created_career_paths,
        count_users_requested_ai_created_career_paths,
        count_ai_created_career_development_plan,
        count_ai_created_career_competencies,
        count_career_frameworks,
        count_users_created_career_frameworks,
        count_career_competencies,
        count_users_created_career_competencies,
        count_career_career_level_resources,
        count_career_development_plans,
        count_users_assigned_career_development_plans,

        -- learning
        count_learning_journeys,
        count_learning_journeys_ai_generated,
        count_users_created_learning_journeys,
        count_users_requested_ai_created_learning_journeys,

        -- performance
        count_performance_feedback_cycles,
        count_performance_goals,
        count_performance_goals_updated,
        count_performance_goal_progress_updates,
        count_performance_goal_owners_updates,
        count_performance_goal_cycles_updates,
        count_performance_goal_status_updates,
        count_performance_goal_approval_status_updates,
        count_performance_goal_due_date_updates,
        count_performance_goal_visibility_updates,
        count_performance_goal_tags_updates,
        count_performance_goal_start_date_updates,
        count_performance_goal_type_updates,
        count_performance_goal_linked_urls_updates,
        count_performance_goal_comments,
        count_performance_goal_cycles,
        count_users_created_goals,
        count_users_updated_performance_goals,
        count_users_updated_goal_progress,
        count_users_updated_goal_owners,
        count_users_updated_goal_cycles,
        count_users_updated_goal_status,
        count_users_updated_goal_approval_status,
        count_users_updated_goal_due_date,
        count_users_updated_goal_visibility,
        count_users_updated_goal_tags,
        count_users_updated_goal_start_date,
        count_users_updated_goal_type,
        count_users_updated_goal_linked_urls,
        count_users_comment_added_goals,
        count_users_created_goal_cycles,

        -- surveys
        count_surveys,
        count_surveys_with_descriptions,
        count_surveys_with_attachments,
        count_users_created_surveys,

        -- reviews
        count_users_approved_feedback,
        count_users_reviewer_approved_feedback,
        count_users_reviewer_rejected_feedback,
        count_users_shared_feedback,
        count_users_peer_nominated_feedback,
        count_users_submitted_feedback,

        -- assignments
        count_created_total_assignments,
        count_created_career_assignments,
        count_created_goal_assignments,
        count_created_journey_assignments,
        count_created_survey_assignments,
        count_created_review_assignments,
        count_created_learning_program_assignments,
        count_users_created_career_assignments,
        count_users_created_goal_assignments,
        count_users_created_journey_assignments,
        count_users_created_survey_assignments,
        count_users_created_review_assignments,
        count_users_created_learning_program_assignments,
        count_users_created_assignments,
        count_assignees_career_assignments,
        count_assignees_goal_assignments,
        count_assignees_journey_assignments,
        count_assignees_survey_assignments,
        count_assignees_review_assignments,
        count_assignees_learning_program_assignments,
        count_assignees_assignments,

        -- assignment completions
        count_journey_completions,
        count_learning_program_completions,
        count_goal_completions,
        count_review_completions,
        count_survey_completions,
        count_assignments_completed,
        count_users_completed_journey_assignments,
        count_users_completed_learning_program_assignments,
        count_users_completed_goal_assignments,
        count_users_completed_review_assignments,
        count_users_completed_survey_assignments,
        count_users_completed_assignments,

        -- engage active users
        count_active_users_engage,
        count_active_users_career,
        count_active_users_learning,
        count_active_users_performance,
        count_active_users_surveys,

        -- misc
        count_assigned_tags,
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
