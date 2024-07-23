-- int_zendesk_support_deel__agent_tickets_daily_activity.yml

{{ config(
    materialized = 'table',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with

/*
 Import CTEs below
 - base_zendesk_support_deel__tickets to get the current status, and created date
 - int_zendesk_support_deel__slas to get the SLA metrics on a ticket and the agent assigned at the time
 - int_zendesk_support_deel__tickets_field_history_rf to capture the slowly changing dimensions
    eg. status, assignee, group and timestamps for solved tickets
 */

tickets_base as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets') }}
),

slas as (
    select *
    from {{ ref('int_zendesk_support_deel__slas') }}
    where metric in ('reply_time', 'requester_wait_time') and sla_breached_at is not null
),

tickets_field_history as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets_field_history_rf') }}
),

ticket_comments as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets_base_conversation') }}
    where role = 'agent'
),

date_spine as (
    select *
    from {{ ref('dim_date') }}
    where date <= current_date
),

tickets_status_history as ( -- calculates some window functions on a subset of the field history (status changes)
    select
        *,
        -- assigns asc/desc order of activity for a field value eg indicates the 1st,2nd,3rd etc time that a ticket was solved
        row_number() over (partition by ticket_id, field_value order by field_updated_at asc) as field_value_order_asc,
        row_number() over (partition by ticket_id, field_value order by field_updated_at desc) as field_value_order_desc,
        -- looks for the next "non closed" status on a ticket. If there are no "non closed" statuses in future, returns null
        lead(iff(field_value in ('closed', 'solved', 'deleted'), null, field_value)) ignore nulls
            over (partition by ticket_id order by field_updated_at) as next_non_closed_field_value
    from
        tickets_field_history

    where field_name = 'status'
),

ticket_sla_count as ( -- aggregates SLA breach count on a ticket x assignee x day level
    select
        ticket_id,
        -- adding no_user_attributed means when there's no agent assigned means that we still capture these actions
        coalesce(sla_breach_assignee_id, 'no_user_attributed') as sla_breach_assignee_id,
        date_trunc('day', sla_breached_at) as sla_breach_date,
        count(iff(instance_id = 1 and metric = 'reply_time', true, null)) as first_reply_breach_count,
        count(iff(instance_id > 1 and metric = 'reply_time', true, null)) as next_reply_breach_count,
        count(iff(metric = 'requester_wait_time', true, null)) as requester_wait_time_breach_count
    from
        slas
    group by 1, 2, 3
),

solved_tickets as ( -- aggregates solved ticket counts and flags on a ticket x assignee x day level
    select
        ticket_id,
        -- adding no_user_attributed means when there's no agent assigned means that we still capture these actions
        coalesce(assigned_user_id, 'no_user_attributed') as assigned_user_id,
        date_trunc('day', field_updated_at) as solved_date,
        boolor_agg(field_value_order_asc = 1) as was_first_solved_by_agent, -- first time the ticket was solved
        boolor_agg(field_value_order_desc = 1) as was_finally_solved_by_agent, -- last time the ticket was solved
        count(field_value_order_asc is not null) as times_solved_by_agent
    from
        tickets_status_history

    where field_value = 'solved'

    group by all
),

ticket_comment_count as (
    select
        ticket_id,
        -- adding no_user_attributed means when there's no agent assigned means that we still capture these actions
        coalesce(user_id::string, 'no_user_attributed') as commenter_user_id,
        date_trunc('day', created) as comment_created_date,
        count(iff(is_public = true, ticket_id, null)) as count_public_comments,
        count(iff(is_public = false, ticket_id, null)) as count_internal_comments
    from
        ticket_comments
    group by all
),

end_date as ( -- assigns an "end date" to a ticket.
-- Tickets are only considered closed if they do not move into a "non closed" status in the future
    select
        ticket_id,
        max(iff(field_value = 'solved', field_updated_at, null)) as max_solved_at,
        max(iff(field_value = 'closed', field_updated_at, null)) as max_closed_at,
        max(iff(field_value = 'deleted', field_updated_at, null)) as max_deleted_at,
        coalesce(max_solved_at, max_closed_at, max_deleted_at) as ticket_end_at,
        date_trunc('day', ticket_end_at) as ticket_closed_date
    from tickets_status_history
    where next_non_closed_field_value is null -- filters for status changes where the ticket does not reopen in future
    group by all
),

tickets as ( -- gets some basic information about the ticket, including the start and end date
    select
        tickets_base.ticket_id,
        -- adding no_user_attributed means when there's no agent assigned means that we still capture these actions
        coalesce(tickets_base.first_escalation_assignee_id, 'no_user_attributed') as first_escalation_assignee_id,
        tickets_base.ticket_linked_organization_id,
        tickets_base.first_escalated_at,
        date_trunc('day', tickets_base.first_escalated_at) as first_escalated_date,
        date_trunc('day', tickets_base.created_at) as created_date,
        created_date as custom_start_date,
        coalesce(end_date.ticket_closed_date, current_date) as custom_end_date,
        tickets_base.status,
        tickets_base.business_unit,
        tickets_base.primary_product_code,
        tickets_base.custom_product_team
    from
        tickets_base
        left join end_date
            on tickets_base.ticket_id = end_date.ticket_id
),

last_daily_updates as ( -- gets the state of the ticket at the end of the day including status, group and assignee
    select
        ticket_id,
        date_trunc('day', field_updated_at) as valid_from_date,
        lead(field_updated_at) over (partition by ticket_id order by field_updated_at asc) as valid_to,
        coalesce(dateadd(day, -1, date_trunc('day', valid_to)), current_date) as valid_to_date,
        ticket_status,
        assigned_group_id,
        assigned_group_name,
        assigned_group_category,
        assigned_user_name,
        assigned_user_id

    from
        tickets_field_history
    where is_last_activity_of_day -- filters for the last activity to happen on the ticket on a day (one row per ticket per day)

),

ticket_activity_joined as ( -- creates a ticket x user x date spine for the days that an "action" happened
    select
        ticket_id,
        assigned_user_id::string as user_id,
        solved_date as date
    from
        solved_tickets
    union
    select
        ticket_id,
        sla_breach_assignee_id::string as user_id,
        sla_breach_date as date
    from
        ticket_sla_count
    union
    select
        ticket_id,
        first_escalation_assignee_id::string as user_id,
        first_escalated_date as date
    from
        tickets
    union
    select
        ticket_id,
        commenter_user_id::string as user_id,
        comment_created_date as date
    from
        ticket_comment_count
),

final as (
    select

        -- Primary ID
        {{ dbt_utils.generate_surrogate_key(['date_spine.date', 't.ticket_id', 'ta.user_id']) }} as ticket_agent_day_key,

        -- IDs
        {{ dbt_utils.generate_surrogate_key(['date_spine.date', 't.ticket_id']) }} as ticket_day_key,
        {{ dbt_utils.generate_surrogate_key(['date_spine.date', 'ta.user_id']) }} as agent_day_key,
        t.ticket_id,
        coalesce(ta.user_id, 'no_user_attributed') as agent_user_id,
        daily_update.assigned_user_id as eod_assigned_agent_id,
        daily_update.assigned_group_id as eod_group_id,
        t.ticket_linked_organization_id,

        -- Strings
        daily_update.ticket_status as eod_status,
        daily_update.assigned_user_name as eod_assigned_agent_name,
        daily_update.assigned_group_name as eod_group_name,
        daily_update.assigned_group_category as eod_group_category,
        t.business_unit,
        t.primary_product_code,
        t.custom_product_team,

        -- Dates
        date_spine.date as d_date,

        -- Numerics
        date_spine.day as d_day_number,
        datediff('days', t.created_date, date_spine.date) as days_since_created,
        coalesce(sla.first_reply_breach_count, 0) as first_reply_breach_count_by_agent,
        coalesce(sla.next_reply_breach_count, 0) as next_reply_breach_count_by_agent,
        coalesce(sla.requester_wait_time_breach_count, 0) as requester_wait_time_breach_count_by_agent,
        coalesce(solved.times_solved_by_agent, 0) as times_solved_by_agent,
        coalesce(comments.count_public_comments, 0) as public_comment_count_by_agent,
        coalesce(comments.count_internal_comments, 0) as internal_comment_count_by_agent,

        -- Booleans
        (t.created_date = date_spine.date) as is_ticket_created,
        coalesce(solved.was_first_solved_by_agent, false) as was_first_solved_by_agent,
        coalesce(solved.was_finally_solved_by_agent, false) as was_finally_solved_by_agent,
        iff(
            t.first_escalated_date = date_spine.date and t.first_escalation_assignee_id = ta.user_id,
            true, false
        ) as is_first_escalated_by_agent

    from
        date_spine
        -- ensures that ticket ids are only joined on the days between the start and end date
        left join tickets as t
            on date_spine.date between date(t.custom_start_date) and date(t.custom_end_date)
        -- joins the user ids onto the tickets on the days when an activity for that user has happened
        left join ticket_activity_joined as ta
            on
                t.ticket_id = ta.ticket_id
                and date_spine.date = ta.date
        -- joins SLA breach count for each ticket x user on the day that it happened
        left join ticket_sla_count as sla
            on
                t.ticket_id = sla.ticket_id
                and date_spine.date = sla.sla_breach_date
                and ta.user_id = sla.sla_breach_assignee_id
        -- joins solved tickets count for each ticket x user on the day that it happened
        left join solved_tickets as solved
            on
                t.ticket_id = solved.ticket_id
                and date_spine.date = solved.solved_date
                and ta.user_id = solved.assigned_user_id
        -- joins comment count for each ticket x user on the day that it happened
        left join ticket_comment_count as comments
            on
                t.ticket_id = comments.ticket_id
                and date_spine.date = comments.comment_created_date
                and ta.user_id = comments.commenter_user_id
        -- joins the ticket state EOD for each day that its active (between the valid from and valid to dates)
        left join last_daily_updates as daily_update
            on
                t.ticket_id = daily_update.ticket_id
                and date_spine.date between date(daily_update.valid_from_date) and date(daily_update.valid_to_date)

    where t.ticket_id is not null
)

select *
from final
