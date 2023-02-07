{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with jira_incorrectly_escalated as (
    select
        ji.issue_id,
        iff(corresponding_type_of_this_request = 'Incorrectly Requested', true, false) as incorrectly_escalated,
        ji.status_category,
        ji.team_owning_the_request
    from {{ ref('int_jira_issues') }} as ji

)

select
    jl.ticket_id,
    jl.issue_id as jira_issue_id,
    jl.issue_key as jira_issue_key,
    jl.created_at as jira_link_created_at,
    jl.updated_at as jira_link_updated_at,
    ji.incorrectly_escalated as was_incorrectly_escalated,
    ji.status_category,
    ji.team_owning_the_request

from
     {{ ref('zd_jira_links_snapshot') }} as jl
left join jira_incorrectly_escalated as ji
    on jl.issue_id = ji.issue_id
where jl.dbt_valid_to is null
