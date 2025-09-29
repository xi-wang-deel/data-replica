-- dim_deel_engage_assignments.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        assignment_id,
        assignable_id,
        company_user_id,
        cohort_id,
        assigned_by_company_user_id,
        created_by_repetition_schedule_id,
        assignment_schedule_id,
        assignable_type,
        repeat_due_date_reminder_unit_slug,
        repeat_due_date_reminder_in_unit,
        created_by_assignment_automation_id,
        is_self_assignment,
        should_send_due_date_reminder,
        deactivated_at,
        due_at,
        created_at,
        updated_at,
        expires_at
    from {{ ref('stg_deel_engage__assignments') }}
)

select * from final
