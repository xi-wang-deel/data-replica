{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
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
        {{ source('zendesk_support', 'satisfaction_rating') }} as sr
        left join {{ ref('zd_users') }} as ur
            on sr.assignee_id = ur.id
    where sr.score != 'offered'
)

select
    assignee_id,
    requester_id,
    agent_scored,
    ticket_id,
    score,
    coalesce(comment, comment2) as comment,
    min(created_at) as created_at
from
    clean_score_comments
group by 1, 2, 3, 4, 5, 6
order by ticket_id desc

