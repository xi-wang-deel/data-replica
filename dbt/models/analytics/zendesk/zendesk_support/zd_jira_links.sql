{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select
    jl.ticket_id,
    jl.issue_id as jira_issue_id,
    jl.issue_key as jira_issue_key,
    jl.created_at as jira_link_created_at,
    jl.updated_at as jira_link_updated_at
--     ji.reporter_id,
--     ji.reporter_name,
--     ji.reporter_email,
--     zdu.name
from
     {{ ref('zd_jira_links_snapshot') }} as jl
-- left join {{ ref('jira_issues') }} as ji   ---dups are caused by error in jira_issues labels and oshd subcategory to be fixed
--     on jl.issue_id = ji.issue_id
-- left join {{ ref('zd_users') }} as zdu
--     on zdu.email = ji.reporter_email
--     and zdu.role = 'agent'
where jl.dbt_valid_to is null
