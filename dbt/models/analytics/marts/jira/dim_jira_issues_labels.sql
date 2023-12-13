-- dim_jira_issues_labels.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'jira',
    tags = ['jira'],
) }}

with labels as (
    select
        i.issue_id,
        i.value as label_value
    from
        {{ ref('stg_jira_deel__issue_multiselect_history') }} as i
    where
        i.is_active = true
        and i.field_id = 'labels'
)

select *
from labels
