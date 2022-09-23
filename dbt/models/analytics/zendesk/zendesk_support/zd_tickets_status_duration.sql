{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with status_history as (
    select
        ticket_id,
        value as status,
        updated as status_update,
        lag(value) over (partition by ticket_id order by updated desc) as next_status,
        lag(updated) over (partition by ticket_id order by updated desc) as next_status_update,
        datediff(minutes, status_update, coalesce(next_status_update, current_timestamp() - interval '3 hours')) / 60 as status_duration_hours   --adding interval cause current_timestamp is in another TimeZone
    from
        {{ ref('zd_tickets_field_history') }}
    where
        field_name = 'status'
    order by updated
)

select
    sh.ticket_id,
    -- general metrics
    sum(case when sh.status = 'closed' then sh.status_duration_hours end) as closed_status_duration_hours,
    sum(case when sh.status = 'solved' then sh.status_duration_hours end) as solved_status_duration_hours,
    sum(case when sh.status = 'hold' then sh.status_duration_hours end) as hold_status_duration_hours,
    sum(case when sh.status = 'open' then sh.status_duration_hours end) as open_status_duration_hours,
    sum(case when sh.status = 'pending' then sh.status_duration_hours end) as pending_status_duration_hours,
    sum(case when sh.status = 'new' then sh.status_duration_hours end) as new_status_duration_hours,
    -- metrics only for EX team
    sum(case when sh.status = 'closed' and sh.status_update >= coalesce(ze.escalated_at, t.created_at) then sh.status_duration_hours end) as ex_closed_status_duration_hours,
    sum(case when sh.status = 'solved' and sh.status_update >= coalesce(ze.escalated_at, t.created_at) then sh.status_duration_hours end) as ex_solved_status_duration_hours,
    sum(case when sh.status = 'hold' and sh.status_update >= coalesce(ze.escalated_at, t.created_at) then sh.status_duration_hours end) as ex_hold_status_duration_hours,
    sum(case when sh.status = 'open' and sh.status_update >= coalesce(ze.escalated_at, t.created_at) then sh.status_duration_hours end) as ex_open_status_duration_hours,
    sum(case when sh.status = 'pending' and sh.status_update >= coalesce(ze.escalated_at, t.created_at) then sh.status_duration_hours end) as ex_pending_status_duration_hours,
    sum(case when sh.status = 'new' and sh.status_update >= coalesce(ze.escalated_at, t.created_at) then sh.status_duration_hours end) as ex_new_status_duration_hours

from status_history sh
left join {{ ref('zd_tickets_escalations') }} ze on ze.ticket_id = sh.ticket_id
left join {{ source('zendesk_support', 'ticket') }} t on t.id = sh.ticket_id
group by 1