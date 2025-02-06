--- int_automation_analytics_workflow_errors.sql

{{ config(
    materialized = 'table',
    schema = 'deel_hr',
    unique_key = 'hris_automation_analytics_id',
    tags = ['deel_hr', 'hourly']
) }}

with final as (
    select
        hris_automation_analytics_id,
        feature,
        key,
        value,
        value_type,
        entity_ref,
        entity_type,
        created_at,
        updated_at
    from {{ ref('stg_deel_public__hris_automation_analytics') }}
    where feature = 'workflowError'
)

select * from final
