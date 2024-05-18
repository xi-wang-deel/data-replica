-- zendesk_support_deel__agg_daily_backlog.sql

{{ config(
    materialized = 'incremental',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
    tags = ['daily'],
    on_schema_change='sync_all_columns'
) }}

with dates as (
    select
        d.date as d_date,
        d.day as d_day_number

    from
        {{ ref('dim_date') }} as d
    where d.date between '2023-06-14' and dateadd(day, -1, current_date())
),

tickets_field_history as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets_field_history_rf') }}
),

ticket_sla_metrics as (
    select
        ticket_id,
        metric,
        sla_name,
        sla_breached_at

    from
        {{ ref('int_zendesk_support_deel__slas') }}
    where
        sla_breached_at is not null
        and metric = 'requester_wait_time'
),

daily_valid_snapshot as (
    select
        ticket_id,
        field_name,
        min(field_updated_at) over (partition by ticket_id) as created_at,
        field_updated_at,
        field_value as last_daily_update,
        field_value_raw as last_daily_update_raw,
        assigned_group_category,
        date_trunc('day', field_updated_at) as valid_from,
        lead(date_trunc('day', field_updated_at)) over (partition by ticket_id, field_name order by field_updated_at asc) as valid_to

    from
        tickets_field_history
    where field_name in ('status', 'assignee_id', 'group_id')
    qualify row_number() over (partition by ticket_id, field_name, date_trunc('day', field_updated_at) order by field_updated_at desc) = 1
    order by 1, 2, 3
),

daily_aggregation as (
    select
        dates.d_date,
        dates.d_day_number,
        sv.ticket_id,
        max(sv.created_at) as created_at,
        max(iff(sv.field_name = 'status', sv.last_daily_update, null)) as last_daily_status,
        max(iff(sv.field_name = 'group_id', sv.last_daily_update, null)) as last_daily_group,
        max(iff(sv.field_name = 'group_id', sv.last_daily_update_raw, null)) as last_daily_group_id,
        max(iff(sv.field_name = 'group_id', sv.assigned_group_category, null)) as last_daily_group_category,
        max(iff(sv.field_name = 'assignee_id', sv.last_daily_update, null)) as last_daily_assignee,
        max(iff(sv.field_name = 'assignee_id', try_cast(sv.last_daily_update_raw as number), null)) as last_daily_assignee_id

    from
        dates
        left join daily_valid_snapshot as sv
            on sv.valid_from < dateadd(day, 1, dates.d_date) and (dates.d_date < sv.valid_to or sv.valid_to is null)
    group by 1, 2, 3
    -- having last_daily_status not in ('closed', 'solved', 'deleted') --noqa
    order by 1 asc, 3 desc
),

zd_tickets as (
    select
        p.d_date,
        p.d_day_number,
        p.ticket_id,
        p.last_daily_status as status,
        lag(p.last_daily_status)
            over (partition by p.ticket_id order by p.d_date asc) as previous_status,
        p.last_daily_group as group_assigned,
        p.last_daily_group_category as group_assigned_category,
        p.last_daily_assignee_id as assigned_agent_id,
        p.last_daily_assignee as assigned_agent,
        datediff('days', p.created_at, p.d_date) as days_since_created,
        iff(ts.sla_breached_at is not null, 1, 0) as is_tpt_sla_breached
    from daily_aggregation as p
        left join ticket_sla_metrics as ts
            on
                p.ticket_id = ts.ticket_id
                and date_trunc('day', ts.sla_breached_at) < dateadd(day, 1, p.d_date)
    order by 1 asc, 3 desc
),

final as (
    select

        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['d_date', 'ticket_id']) }} as key,

        -- IDs
        ticket_id,
        assigned_agent_id,

        -- Strings
        status,
        group_assigned,
        group_assigned_category,
        assigned_agent,

        -- Numerics
        d_day_number,
        days_since_created,


        -- Booleans
        is_tpt_sla_breached,
        iff(previous_status is null, true, null) as is_created,
        iff(status not in ('closed', 'solved', 'deleted') and previous_status in ('closed', 'solved', 'deleted'), true, null) as is_reopened,
        iff(status not in ('closed', 'solved', 'deleted'), true, null) as is_backlog,
        iff(status in ('closed', 'solved', 'deleted'), true, null) as is_solved,


        -- Dates
        d_date


        -- Timestamps


        -- Semi-structured data


    from
        zd_tickets
    where
        previous_status is null
        or (status in ('closed', 'solved', 'deleted') and previous_status not in ('closed', 'solved', 'deleted'))
        or status not in ('closed', 'solved', 'deleted')
    order by d_date asc, ticket_id asc--noqa: AM06
)

select
    *,

    -- Identify incremental records
    {% if is_incremental() %}
        'incremental' as build_source
    {% else %}
        'full' as build_source {% endif %}
from final

-- Filtering rows on an incremental run
{% if is_incremental() %}
    where d_date > (select max(d_date) from {{ this }})
{% endif %}
