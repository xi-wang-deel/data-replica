-- deel_hr_errors.sql

{{
config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['deel_hr', 'hourly']
    )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['step_histories.hris_workflow_step_history_id', 'histories.hris_workflow_execution_id']) }}
            as unique_key,
        workflows.hris_workflow_id,
        step_histories.hris_workflow_step_history_id,
        histories.hris_workflow_execution_id,
        organizations.name,
        organizations.organization_id,
        step_histories.error_message,
        case
            when step_histories.status = upper('failed') then errors.value
            when step_histories.status != upper('failed') then '0 - Success' else 'unknown error'
        end as error_category
    from {{ ref('stg_deel_public__hris_workflows') }} as workflows
        inner join {{ ref('stg_deel_public__organizations') }} as organizations
            on workflows.organization_id = organizations.organization_id
        inner join {{ ref('stg_deel_public__hris_workflow_histories') }} as histories
            on workflows.hris_workflow_id = histories.hris_workflow_id
        inner join {{ ref('stg_deel_public__hris_workflow_step_histories') }} as step_histories
            on histories.hris_workflow_execution_id = step_histories.hris_workflow_history_id
        inner join {{ ref('int_automation_analytics_workflow_errors') }} as errors
            on step_histories.oid = errors.entity_ref
    where step_histories.status = upper('failed')
)

select * from final
