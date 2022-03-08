{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "playvox",
    tags = ["playvox"]
) }}

with users as (
    select
    user_id,
    concat( u.name, ' ', u.last_name) as full_name
    from
        {{ ref('playvox_users') }} as u
)

select
    pe.zendesk_ticket_id,
    pe.agent_id,
    u1.full_name as agent,
    pe.team_leader_id,
    u2.full_name as team_leader,
    pe.monitor_id,
    u3.full_name as evaluator,
    pe.workload_id,
    --falta el workload name
    pe.evaluation_id,
    pe.evaluation_time,
    pe.score as points,
----missing max score
    pe.score_avg as qa_score,
----missing goal
----missing achieved  no es pe.passed as achieved,
    pe.date_created,
    pe.agent_agree as signed, --yes/no
    pe.feedback,
    pe.total_errors

from
    {{ ref('playvox_evaluations') }} as pe
    left join users as u1
        on u1.user_id = pe.agent_id
    left join users as u2
        on u2.user_id = pe.team_leader_id
    left join users as u3
        on u3.user_id = pe.monitor_id
