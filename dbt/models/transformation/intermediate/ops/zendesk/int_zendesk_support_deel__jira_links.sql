--int_zendesk_support_deel__jira_links.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['zendesk_support']
) }}

with

incorrectly_requested as (
    select
        issue_id,
        min(field_updated_at) as first_incorrectly_escalated_at,
        min_by(author_id, field_updated_at) as first_incorrectly_escalated_user_id,
        min_by(field_value_name, case when field_id = 'customfield_10413' then field_updated_at end) as correct_team,
        min_by(field_value_name, case when field_id in ('customfield_10403', 'customfield_10405') then field_updated_at end) as decline_reason
    from
        {{ ref('base_jira_deel__field_history') }}
    where
        -- this method below has now been deprecated
        (
            field_value_raw = '11014' -- this is the "incorrectly requested" entry for for the field "corresponding_type_of_this_request"
            or field_id = 'customfield_10413'
        )
        or (
            field_id in ('customfield_10403', 'customfield_10405') -- this is the "reason" for incorrect escalations, decline reason, and decline reason 2
            and field_value_raw in ('10990', '10984', '24577', '24576')
        )-- decline reason is "Incorrect Escalation to L2" or "Not Enough Information"
    group by 1
),

jira_datapoints as (
    select
        ji.issue_id,
        ji.project_key,
        iff(
            ji.corresponding_type_of_this_request = 'Incorrectly Requested'
            or ji.decline_reason in ('Not Enough Information', 'Incorrect escalation to L2'),
            true,
            false
        ) as was_incorrectly_escalated,
        ji.status_category,
        coalesce(ji.team_owning_the_request, ji.sop_team) as team_owning_the_request,
        ji.issue_type,
        ji.group_category,
        ji.resolved_at,
        i.first_incorrectly_escalated_at,
        i.first_incorrectly_escalated_user_id,
        i.correct_team,
        i.decline_reason
    from
        {{ ref('int_jira_deel__issues') }} as ji
        left join incorrectly_requested as i
            on ji.issue_id = i.issue_id
),

final as (
    select

        -- IDs
        jl.link_id,
        jl.ticket_id,
        jl.issue_id as jira_issue_id,
        ji.first_incorrectly_escalated_user_id as first_incorrectly_escalated_jira_user_id,

        -- Strings
        jl.issue_key as jira_issue_key,
        ji.project_key as jira_project_key,
        ji.status_category,
        ji.team_owning_the_request,
        ji.issue_type,
        ji.group_category,
        ji.correct_team,
        ji.decline_reason,

        -- Numerics


        -- Booleans
        ji.was_incorrectly_escalated,

        -- Dates


        -- Timestamps
        jl.created_at as jira_link_created_at,
        jl.updated_at as jira_link_updated_at,
        ji.resolved_at as jira_resolved_at,
        ji.first_incorrectly_escalated_at

        -- Semi-structured data


    from
        {{ ref('stg_api_zendesk_support_deel__jira_links') }} as jl
        left join jira_datapoints as ji
            on jl.issue_id = ji.issue_id

    where ji.issue_id is not null -- remove deleted issues
)

select *
from final
