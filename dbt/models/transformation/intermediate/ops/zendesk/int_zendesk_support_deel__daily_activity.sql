-- int_zendesk_support_deel__daily_activity.sql

{{ config(
    materialized = 'incremental',
    schema = 'zendesk_support',
    tags = ['daily'],
    unique_key = 'key',
    on_schema_change='sync_all_columns',
    enabled = False
) }}

with dates as (
    select
        dates.date as d_date,
        dates.day as d_day_number

    from
        {{ ref('dim_date') }} as dates
    where
        dates.date between '2023-06-14' and dateadd(day, -1, current_date())
        {% if is_incremental() %}

            -- this filter will only be applied on an incremental run
            -- (uses >= to include records arriving later on the same day as the last run of this model)
            and dates.date >= (select max(d_date) from {{ this }})

        {% endif %}
),

tickets_field_history as (
    select
        tfh.ticket_id,
        min(tfh.field_updated_at::date) over (partition by tfh.ticket_id) as created_at,
        max(
            case
                when
                    tfh.field_name = 'status' and tfh.is_field_last_activity = true and tfh.field_value in ('solved', 'closed', 'deleted')
                    then tfh.field_updated_at::date
            end
        ) over (partition by tfh.ticket_id) as closed_at,
        --case when sum(case when tfh.field_name = 'status' and tfh.field_value = 'open' then 1 else 0 end) over (partition by tfh.ticket_id, tfh.field_updated_at::date) > 0 then true else false end as was_in_open_status_during_day,
        tfh.field_name,
        tfh.field_updated_at::date as field_updated_at,
        tfh.field_value,
        tfh.field_value_raw,
        tfh.assigned_group_category

    from {{ ref('int_zendesk_support_deel__tickets_field_history_rf') }} as tfh
    where
        tfh.field_name in ('status', 'assignee_id', 'group_id')
    qualify
        row_number() over (partition by tfh.ticket_id, tfh.field_name, date_trunc('day', tfh.field_updated_at) order by tfh.field_updated_at desc) = 1
),

ticket_sla_metrics as (
    select
        ticket_id,
        sla_breached_at
    from
        {{ ref('base_zendesk_support_deel__slas') }}
    where
        sla_breached_at is not null
        and metric = 'requester_wait_time'
),

daily_valid_snapshot as (
    select
        ticket_id,
        field_name,
        created_at,
        closed_at,
        --iff(was_in_open_status_during_day = true and field_updated_at != created_at, true, null) as was_reopened_during_day,
        field_updated_at,
        field_value as last_daily_update,
        field_value_raw as last_daily_update_raw,
        assigned_group_category,
        date_trunc('day', field_updated_at) as valid_from,
        coalesce(
            lead(date_trunc('day', field_updated_at)) over (partition by ticket_id, field_name order by field_updated_at asc),
            dateadd(day, 1, closed_at),
            dateadd(day, 1, current_date)
        ) as valid_to


    from
        tickets_field_history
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
            on
                sv.valid_from < dateadd(day, 1, dates.d_date)
                and (dates.d_date < sv.valid_to)
    group by 1, 2, 3
),

zd_tickets as (
    select
        p.d_date,
        p.d_day_number,
        p.ticket_id,
        p.last_daily_status as status,
        lag(p.last_daily_status) over (partition by p.ticket_id order by p.d_date asc) as previous_status,
        p.last_daily_group as group_assigned,
        p.last_daily_group_category as group_assigned_category,
        p.last_daily_assignee_id as assigned_agent_id,
        p.last_daily_assignee as assigned_agent,
        datediff('days', p.created_at, p.d_date) as days_since_created,
        iff(ts.sla_breached_at is not null, true, false) as is_tpt_sla_breached
    from daily_aggregation as p
        left join ticket_sla_metrics as ts
            on
                p.ticket_id = ts.ticket_id
                and date_trunc('day', ts.sla_breached_at) < dateadd(day, 1, p.d_date)
),

int_zendesk_support_deel__tickets as ( -- Todo: revisit how this activity model leverages field history for status change and int_tickets for key timestamps of activity
    select *
    from {{ ref('int_zendesk_support_deel__tickets') }}
),

final as (
    select

        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['t.d_date', 't.ticket_id']) }} as key,

        -- IDs
        t.ticket_id,
        t.assigned_agent_id,
        int_t.ticket_linked_organization_id,

        -- Strings
        t.status,
        t.group_assigned,
        t.group_assigned_category,
        t.assigned_agent,
        int_t.business_unit,
        int_t.primary_product_code,
        int_t.custom_product_team,

        -- Numerics
        t.d_day_number,
        t.days_since_created,


        -- Booleans
        t.is_tpt_sla_breached,
        iff(t.previous_status is null and t.days_since_created = 0, true, null) as is_created, -- Todo: check if deleted tickets should be included
        iff(t.d_date = int_t.first_escalated_at::date, true, null) as is_first_escalated,
        iff(t.status not in ('closed', 'solved', 'deleted') and t.previous_status in ('closed', 'solved', 'deleted'), true, null) as is_reopened,
        --iff(tfh.was_reopened_during_day = true and t.status in ('closed', 'solved', 'deleted'), true, null) as is_reopened,
        iff(t.status not in ('closed', 'solved', 'deleted'), true, null) as is_backlog,
        iff(t.status in ('closed', 'solved', 'deleted'), true, null) as is_solved,

        -- Dates
        t.d_date


        -- Timestamps


        -- Semi-structured data


    from
        zd_tickets as t
        left join int_zendesk_support_deel__tickets as int_t
            on t.ticket_id = int_t.ticket_id
    --left join daily_valid_snapshot as tfh
    --   on t.ticket_id = tfh.ticket_id
    --   and tfh.field_name = 'status'
    --  and tfh.field_updated_at = t.d_date
    where
        t.previous_status is null
        --or tfh.was_reopened_during_day = true
        or (t.status in ('closed', 'solved', 'deleted') and t.previous_status not in ('closed', 'solved', 'deleted'))
        or t.status not in ('closed', 'solved', 'deleted')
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
