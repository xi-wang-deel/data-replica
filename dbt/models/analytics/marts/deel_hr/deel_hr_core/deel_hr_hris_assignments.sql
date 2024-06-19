-- deel_hr_hris_assignments.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['deel_hr', 'daily']
    )
}}

with final as (
    select
        hris_assignment_id,
        hris_assignment_oid,
        organization_id,
        hris_workflow_id,
        assignment_title,
        assignment_description,
        target_page,
        target_custom_url,
        target_custom_title,
        assignment_status,
        created_by,
        reminder_sent,
        _fivetran_synced,
        due_date,
        created_at,
        completed_at,
        remind_at

    from {{ ref('stg_deel_public__hris_assignments') }}
)

select *
from final
