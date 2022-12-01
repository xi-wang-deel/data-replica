{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with base as (
    select
       tfh.ticket_id,
       tfh.value,
       u.name,
       u.support_team_lead,
       u.pod_affiliation,
       u.user_age,
       u.agent_cohort,
       u.agent_cohort_starting_flag,
       (case when tfh.field_name = 'assignee_id' then tfh.updated end) as initially_assigned
    from {{ ref('zd_tickets_field_history') }} as tfh
        left join {{ ref('zd_users') }} as u
            on u.id = try_cast(tfh.value as integer)
    where tfh.field_name = 'assignee_id'
    and tfh.value is not null
    and u.role in ('agent')
),

base2 as (
    select
        ticket_id,
        value,
        name,
        support_team_lead,
        pod_affiliation,
        user_age,
        agent_cohort,
        agent_cohort_starting_flag,
        initially_assigned,
        min(initially_assigned) over (partition by ticket_id) as min_assigned
    from base
)

select
    ticket_id,
    value,
    name,
    support_team_lead,
    pod_affiliation,
    user_age,
    agent_cohort,
    agent_cohort_starting_flag,
    initially_assigned
from base2
where initially_assigned = min_assigned
and name is not null