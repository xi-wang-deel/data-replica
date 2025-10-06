-- deel_hr_workflows.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    unique_key = 'hris_workflow_id',
    tags = ['deel_hr', 'hourly']
    )
}}

with final as (
    select
        a.hris_workflow_id,
        a.oid,
        a.organization_id,
        a.created_by,
        a.modified_by,
        a.name,
        a.description,
        a.is_active,
        a.last_triggered_at,
        a.next_trigger_at,
        a.modified_at,
        a.created_at,
        b.workflow_creation_started,
        b.workflow_creation_completed
    from {{ ref('stg_deel_public__hris_workflows') }} as a
        left join {{ ref('int_automation_analytics_workflows') }} as b
            on try_to_numeric(a.hris_workflow_id) = try_to_numeric(b.hris_workflow_id)
)

select
    *,
    coalesce(
        row_number() over (partition by organization_id order by created_at, hris_workflow_id) = 1,
        false
    ) as is_first_organization_workflow

from final
