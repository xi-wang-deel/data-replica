--int_zendesk_support_deel__jira_links.sql

{{ config(
    materialized = 'table',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with jira_datapoints as (
    select
        ji.issue_id,
        iff(ji.corresponding_type_of_this_request = 'Incorrectly Requested', true, false) as was_incorrectly_escalated,
        ji.status_category,
        ji.team_owning_the_request,
        ji.issue_type
    from
        {{ ref('int_jira_deel__issues') }} as ji
)

select

    -- IDs
    jl.link_id,
    jl.ticket_id,
    jl.issue_id as jira_issue_id,

    -- Strings
    jl.issue_key as jira_issue_key,
    ji.status_category,
    ji.team_owning_the_request,
    ji.issue_type,

    -- Numerics


    -- Booleans
    ji.was_incorrectly_escalated,

    -- Dates


    -- Timestamps
    jl.created_at as jira_link_created_at,
    jl.updated_at as jira_link_updated_at

    -- Semi-structured data


from
    {{ ref('stg_api_zendesk_support_deel__jira_links') }} as jl
    left join jira_datapoints as ji
        on jl.issue_id = ji.issue_id
