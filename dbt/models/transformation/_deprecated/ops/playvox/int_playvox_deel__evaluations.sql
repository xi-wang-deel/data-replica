-- int_playvox_deel__evaluations.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['playvox'],
    enabled = false
) }}

with users as (
    select
        u.user_id,
        concat(u.name, ' ', u.last_name) as full_name,
        u.status as user_status,
        zdu.support_team_lead,
        zdu.pod_affiliation,
        zdu.user_age as agent_age,
        zdu.agent_cohort,
        zdu.agent_cohort_starting_flag
    from
        {{ ref('stg_playvox_deel__users') }} as u
        left join
            {{ ref('int_zendesk_support_deel__users') }} as zdu
            on u.email = zdu.email
    where u.platform in ('deel', 'deel2')
),

final as (
    select
        pe.zendesk_ticket_id,
        pe.jira_issue_key_id,
        pe.agent_id,
        u1.full_name as agent,
        u1.user_status,
        u1.support_team_lead,
        u1.pod_affiliation,
        u1.agent_age,
        u1.agent_cohort,
        u1.agent_cohort_starting_flag,
        iff(pe.date_created > u1.agent_cohort_starting_flag, true, false) as agent_cohort_flag,
        pe.team_leader_id,
        u2.name as team_leader,
        u2.description as team_name,
        pe.monitor_id,
        u3.full_name as evaluator,
        pe.workload_id,
        pw.name as workload_name,
        pe.evaluation_id,
        pe.evaluation_time,
        pe.score as points,
        pe.score_avg as qa_score,
        sc.target as scorecard_goal,
        case
            when (sc.target - pe.score_avg) > 0 then 'NO'
            else 'YES'
        end as is_goal_achieved,
        pe.date_created as evaluation_date,
        pe.updated_at as evaluation_updated_date,
        pe.agent_agree as signed_date,
        case
            when pe.agent_agree is not null then 'YES'
            else 'NO'
        end as is_evaluation_signed,
        pe.feedback,
        pe.total_errors,
        pe.scorecard_id,
        pe.platform,
        case
            when pe.platform = 'deel' then 'CX'
            when pe.platform = 'deel2' then 'HRX'
        end as deel_department,
        sc.name as scorecard_name,
        iff(sc.name like '%QA%', true, false) as is_qa_scorecard

    from
        {{ ref('stg_playvox_deel__evaluations') }} as pe
        left join users as u1
            on pe.agent_id = u1.user_id
        left join {{ ref('stg_playvox_deel__teams') }} as u2
            on
                pe.team_id = u2.team_id
                and pe.platform = u2.platform
        left join users as u3
            on pe.monitor_id = u3.user_id
        left join {{ ref('stg_playvox_deel__scorecards') }} as sc
            on
                pe.scorecard_id = sc.scorecard_id
                and pe.platform = sc.platform
        left join {{ ref('stg_playvox_deel__assignments') }} as pa
            on
                pe.workload_id = pa.workload_assignment_id
                and pe.agent_id = pa.user_id
                and pe.platform = pa.platform
        left join {{ ref('stg_playvox_deel__workloads') }} as pw
            on
                pa.workload_id = pw.workload_id
                and pe.platform = pw.platform
    where
        pe.status = 'active'
        and pe.platform in ('deel', 'deel2')
)

select
    --Primary Key

    -- IDs
    zendesk_ticket_id,
    jira_issue_key_id,
    agent_id,
    team_leader_id,
    monitor_id,
    workload_id,
    evaluation_id,
    scorecard_id,
    workload_name,

    -- Strings
    agent,
    user_status,
    support_team_lead,
    pod_affiliation,
    team_leader,
    team_name,
    evaluator,
    feedback,
    scorecard_name,
    platform,
    concat(
        iff(platform = 'deel', 'https://deel.playvox.com/quality/scorecard-answers/', 'https://deel2.playvox.com/quality/scorecard-answers/'),
        evaluation_id
    ) as evaluation_link,
    deel_department,

    -- Numerics
    agent_age,
    points,
    qa_score,
    scorecard_goal,
    total_errors,
    evaluation_time,

    -- Booleans
    agent_cohort_flag,
    is_goal_achieved,
    is_evaluation_signed,
    is_qa_scorecard,

    -- Dates

    -- Timestamps
    agent_cohort,
    agent_cohort_starting_flag,
    evaluation_date,
    evaluation_updated_date,
    signed_date

    -- Semi-structured data

from
    final
