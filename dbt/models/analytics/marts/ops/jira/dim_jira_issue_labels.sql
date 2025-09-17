-- dim_jira_issue_labels

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'jira',
    tags = ['jira'],
) }}

with labels as (
    select
        -- IDs
        i.issue_id,

        -- Strings
        i.value as label_value

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        -- Semi-structured data
    from
        {{ ref('stg_jira_deel__issue_multiselect_history') }} as i
    where
        i.is_active = true
        and i.field_id = 'labels'
)

select *
from labels
