{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select
    date_trunc('day', t.updated) as date,
    t.user_id,
    t.user_name as agent_name,
    u.support_team_lead,
    sum(case when t.new_status in ('open', 'reopened') then 1 else 0 end) as count_daily_engagement,
    sum(case when t.value in ('pending') then 1 else 0 end) as count_daily_pending,
    sum(case when t.value in ('hold') then 1 else 0 end) as count_daily_hold,
    sum(case when t.value in ('solved') then 1 else 0 end) as count_daily_solved

from
    {{ ref('zd_tickets_field_history') }} as t
    left join {{ ref('zd_users') }} as u
        on t.user_id = u.id
where t.user_role = 'agent'
group by 1,2,3,4
order by 1,2,3,4


