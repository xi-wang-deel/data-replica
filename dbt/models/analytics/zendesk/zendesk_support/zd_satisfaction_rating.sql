{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

with clean_score_comments as (
    select
        sr.assignee_id,
        sr.requester_id,
        ur.name as agent_scored,
        sr.ticket_id,
        sr.score,
        sr.comment,
        sr.created_at,
        lag(comment) over (partition by ticket_id, agent_scored order by sr.created_at desc) as comment2
    from
        {{ source('zendesk_support', 'satisfaction_rating') }} as sr
        left join {{ source('zendesk_support', 'user') }} as ur
                on assignee_id = ur.id
    where score != 'offered'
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

