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

ticket_sla_metrics as (
    select
        ticket_id,
        metric,
        sla_name,
        sla_breached_at

    from
        {{ ref('int_zendesk_support_deel__slas') }}
    where sla_breached_at is not null
    and metric = 'requester_wait_time'
),

last_daily_status as (
    select
        t.ticket_id,
        t.created_at,
        t.group_assigned,
        t.group_assigned_category,
        t.user_id as assigned_agent_id,
        t.user_name as assigned_agent,
        t.updated as date_status,
        t.value as last_daily_status

    from
        {{ ref('int_zendesk_support_deel__tickets_field_history') }} as t
    where t.field_name = 'status'
    qualify row_number() over(partition by t.ticket_id, date_trunc('day', t.updated) order by t.updated desc) = 1
),

status_valid_snapshot as (
    select
        ticket_id,
        created_at,
        group_assigned,
        group_assigned_category,
        assigned_agent_id,
        assigned_agent,
        date_trunc('day', date_status) as valid_from,
        last_daily_status as status,
        lead(date_trunc('day', date_status)) over (partition by ticket_id order by date_status asc) as valid_to

    from
        last_daily_status
),

zd_tickets as (
    select
        dates.d_date,
        dates.d_day_number,
        sv.ticket_id,
        sv.status,
        sv.group_assigned,
        sv.group_assigned_category,
        sv.assigned_agent_id,
        sv.assigned_agent,
        datediff('days', sv.created_at, dates.d_date) as days_since_created,
        iff(ts.sla_breached_at is not null, 1, 0) as is_tpt_sla_breached

    from
        dates
        left join status_valid_snapshot as sv
            on sv.valid_from < dateadd(day, 1, dates.d_date) and (sv.valid_to > dates.d_date or sv.valid_to is null)
        left join ticket_sla_metrics as ts
            on ts.ticket_id = sv.ticket_id
        and date_trunc('day', ts.sla_breached_at) < dateadd(day, 1, dates.d_date)
        qualify
            sv.valid_from = max(sv.valid_from) over (partition by sv.ticket_id, dates.d_date)
),

final as (
    select

        -- Primary key
        {{ dbt_utils.surrogate_key(['d_date', 'ticket_id']) }} as key,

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


        -- Dates
        d_date


        -- Timestamps


        -- Semi-structured data


    from
         zd_tickets
    where status not in ('closed', 'solved', 'deleted')
    order by d_date asc, ticket_id asc
)

select *,

    -- Identify incremental records
    {% if is_incremental() %}
        'incremental'
    {% else %}
        'full'{% endif %} as build_source
from final

    -- Filtering rows on an incremental run
    {% if is_incremental() %}
    where d_date > (select max(d_date) from {{ this }})
    {% endif %}