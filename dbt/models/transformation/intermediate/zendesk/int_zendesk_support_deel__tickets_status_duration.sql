--int_zendesk_support_deel__tickets_status_duration.sql

{{ config(
    materialized = 'table',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with status_history as (
    select
        ticket_id,
        value as status,
        updated as status_update,
        lag(value) over (partition by ticket_id order by updated desc) as next_status,
        lag(updated) over (partition by ticket_id order by updated desc) as next_status_update,
        datediff(minutes, status_update, coalesce(next_status_update, current_timestamp())) / 60 as status_duration_hours,
        rank() over (partition by ticket_id, value order by updated desc) as rank
    from
        {{ ref('stg_zendesk_support_deel__tickets_field_history') }}
    where
        field_name = 'status'
    order by updated
),

escalated_to_ex as (
    select
        ticket_id,
        min(updated) as escalated_to_ex_at
    from
        {{ ref('stg_zendesk_support_deel__tickets_tag_history') }}
    where tag in ('escalate_to_emp_exp')
    group by ticket_id
)

select

    -- IDs
    status_history.ticket_id,

    -- Strings


    -- Numerics
    -- general metrics
    sum(case when status_history.status = 'closed' then status_history.status_duration_hours end) as closed_status_duration_hours,
    sum(case when status_history.status = 'solved' then status_history.status_duration_hours end) as solved_status_duration_hours,
    sum(case when status_history.status = 'hold' then status_history.status_duration_hours end) as hold_status_duration_hours,
    sum(case when status_history.status = 'open' then status_history.status_duration_hours end) as open_status_duration_hours,
    sum(case when status_history.status = 'pending' then status_history.status_duration_hours end) as pending_status_duration_hours,
    sum(case when status_history.status = 'new' then status_history.status_duration_hours end) as new_status_duration_hours,
    sum(case when status_history.status = 'solved' and status_history.rank != 1 then status_history.status_duration_hours end)
        as partial_inbetween_solved_status_duration_hours,
    -- metrics only for EX team
    sum(
        case
            when
                status_history.status = 'closed' and status_history.status_update >= coalesce(esc_ex.escalated_to_ex_at, tickets.created_at)
                then status_history.status_duration_hours
        end
    )
        as ex_closed_status_duration_hours,
    sum(
        case
            when
                status_history.status = 'solved' and status_history.status_update >= coalesce(esc_ex.escalated_to_ex_at, tickets.created_at)
                then status_history.status_duration_hours
        end
    )
        as ex_solved_status_duration_hours,
    sum(
        case
            when
                status_history.status = 'hold' and status_history.status_update >= coalesce(esc_ex.escalated_to_ex_at, tickets.created_at)
                then status_history.status_duration_hours
        end
    )
        as ex_hold_status_duration_hours,
    sum(
        case
            when
                status_history.status = 'open' and status_history.status_update >= coalesce(esc_ex.escalated_to_ex_at, tickets.created_at)
                then status_history.status_duration_hours
        end
    )
        as ex_open_status_duration_hours,
    sum(
        case
            when
                status_history.status = 'pending' and status_history.status_update >= coalesce(esc_ex.escalated_to_ex_at, tickets.created_at)
                then status_history.status_duration_hours
        end
    )
        as ex_pending_status_duration_hours,
    sum(
        case
            when
                status_history.status = 'new' and status_history.status_update >= coalesce(esc_ex.escalated_to_ex_at, tickets.created_at)
                then status_history.status_duration_hours
        end
    )
        as ex_new_status_duration_hours

-- Booleans


-- Dates


-- Timestamps


-- Semi-structured data


from
    status_history as status_history
    left join escalated_to_ex as esc_ex
        on status_history.ticket_id = esc_ex.ticket_id
    left join {{ ref('stg_zendesk_support_deel__tickets') }} as tickets
        on status_history.ticket_id = tickets.ticket_id
group by status_history.ticket_id
