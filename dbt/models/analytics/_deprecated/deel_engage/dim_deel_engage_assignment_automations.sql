-- dim_deel_engage_assignment_automations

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
        assignment_automation_id,
        assignment_automatable_id,
        automation_trigger_id,
        created_by_company_user_id,
        assignment_automatable_type,
        is_active,
        created_at,
        updated_at,
        deleted_at
    from {{ ref('stg_deel_engage__assignment_automations') }}
)

select * from final
