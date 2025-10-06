-- gsc_shield_tasks_with_jira_issues.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'zapier',
    tags = ['daily']
) }}

with fact_ops_workbench_tasks as (

    select *
    from {{ ref('fact_ops_workbench_tasks') }}

),

fact_ops_workbench_task_jira_issues as (

    select *
    from {{ ref('fact_ops_workbench_task_jira_issues') }}

),

final as (

    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key([
            'tasks.task_id',
            'coalesce(cast(jira_issues.jira_issue_key as string), \'NO_JIRA_ISSUE\')'
        ]) }} as gsc_shield_tasks_with_jira_issues_id,

        -- IDs
        tasks.task_id,

        -- Strings
        tasks.admin_link,
        tasks.name,
        tasks.task_type_name,
        tasks.assignee_email,
        tasks.country,
        jira_issues.jira_issue_status,
        jira_issues.jira_issue_key,
        tasks.custom_status,
        tasks.source_type,

        -- Numerics


        -- Booleans


        -- Dates


        -- Timestamps


        -- Semi-structured data
        tasks.custom_fields_details

        -- Other


    from fact_ops_workbench_tasks as tasks
        left join fact_ops_workbench_task_jira_issues as jira_issues
            on tasks.task_id = jira_issues.task_id
    where
        tasks.source_type in ('GSC___MANUAL_SHIELD_COR', 'SHIELD_MANUAL_APPROVALS')
        and jira_issues.jira_issue_key is not null
    group by all

)

select *
from final
