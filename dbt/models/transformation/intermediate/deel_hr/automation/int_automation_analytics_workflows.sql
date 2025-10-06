-- int_automation_analytics_workflows.sql

{{ config(
    materialized = 'table',
    schema = 'deel_hr',
    unique_key = 'hris_workflow_id',
    tags = ['deel_hr', 'hourly']
) }}

with final as (
    select
        entity_ref as hris_workflow_id,
        max(hris_automation_analytics_id) as hris_automation_analytics_id,
        try_to_timestamp(max(case when key = 'workflowCreationStarted' then value end)) as workflow_creation_started,
        try_to_timestamp(max(case when key = 'workflowCreationCompleted' then value end)) as workflow_creation_completed,
        max(entity_type) as feature,
        max(created_at) as created_at,
        max(updated_at) as updated_at
    from {{ ref('stg_deel_public__hris_automation_analytics') }}
    where feature = 'WORKFLOWS'
    group by all
)

select *
from final
