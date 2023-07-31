{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "playvox",
    tags = ["playvox"]
) }}

with users as (
    select
    u.user_id,
    concat(u.name, ' ', u.last_name) as full_name,
    zdu.support_team_lead,
    zdu.pod_affiliation,
    zdu.user_age as agent_age,
    zdu.agent_cohort,
    zdu.agent_cohort_starting_flag
    from
        {{ ref('playvox_users') }} as u
    left join
        {{ ref('int_zendesk_support_deel__users') }} as zdu
        on zdu.email = u.email
    where u.platform in ('deel', 'deel2')
)

select
    pe.zendesk_ticket_id,
    pe.jira_issue_key_id,
    pe.agent_id,
    u1.full_name as agent,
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
    {{ ref('playvox_evaluations') }} as pe
    left join users as u1
        on u1.user_id = pe.agent_id
    left join {{ ref('playvox_teams') }} as u2
        on u2.team_id = pe.team_id
        and u2.platform = pe.platform
    left join users as u3
        on u3.user_id = pe.monitor_id
    left join {{ ref('playvox_scorecards') }} as sc
        on sc.scorecard_id = pe.scorecard_id
        and sc.platform = pe.platform
    left join {{ ref('playvox_assignments') }} as pa
        on pe.workload_id = pa.workload_assignment_id
        and pe.agent_id = pa.user_id
        and pa.platform = pe.platform
    left join {{ ref('playvox_workloads') }} as pw
        on pa.workload_id = pw.workload_id
        and pw.platform = pe.platform
where pe.status = 'active'
and pe.platform in ('deel', 'deel2')