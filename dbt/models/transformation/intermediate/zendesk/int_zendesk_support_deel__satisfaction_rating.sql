--int_zendesk_support_deel__satisfaction_rating.sql

{{ config(
    materialized = 'table',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with clean_score_comments as (
    select
        sr.assignee_id,
        sr.requester_id,
        ur.name as agent_scored,
        ur.support_team_lead,
        ur.pod_affiliation,
        sr.ticket_id,
        sr.score,
        sr.comment,
        sr.created_at,
        lag(sr.comment) over (partition by sr.ticket_id, agent_scored order by sr.created_at desc) as comment2
    from
        {{ ref('stg_zendesk_support_deel__satisfaction_rating') }} as sr
        left join {{ ref('stg_zendesk_support_deel__users') }} as ur
            on sr.assignee_id = ur.user_id
    where sr.score != 'offered'
)

select

    -- IDs
    assignee_id,
    requester_id,
    ticket_id,

    -- Strings
    agent_scored,
    coalesce(comment, comment2) as comment,

    -- Numerics
    score,

    -- Booleans


    -- Dates


    -- Timestamps
    min(created_at) as created_at

    -- Semi-structured data


from
    clean_score_comments
group by 1, 2, 3, 4, 5, 6
order by 3 desc
