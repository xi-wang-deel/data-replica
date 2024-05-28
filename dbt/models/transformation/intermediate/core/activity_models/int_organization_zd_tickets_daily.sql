-- int_organization_zd_tickets_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with date_base as ( -- import date values for date spine
    select
        date,
        is_month_last_day_or_now
    from {{ ref('dim_date') }}
    where date <= current_date()
),

zd_tickets_daily as ( -- import zendesk activity model
    select *
    from {{ ref('int_zd_ticket_daily') }}
),

ticket_org_ranges as ( -- get start and end date per org - used in date spine
    select
        organization_id,
        business_unit,
        min(date)::date as start_date,
        max(date)::date as end_date
    from zd_tickets_daily
    group by 1, 2
),

ticket_org_date_spine as ( -- create spine using start and end dates for each org
    select
        d.date,
        d.is_month_last_day_or_now,
        tor.organization_id,
        tor.business_unit
    from
        date_base as d
        inner join ticket_org_ranges as tor
            on d.date between tor.start_date and tor.end_date
),

ticket_metrics_daily as ( -- group by day and create zendesk KPI
    select
        date,
        organization_id,
        business_unit,
        count(distinct ticket_id) as zd_tickets_created
    from zd_tickets_daily
    group by 1, 2, 3
),

final as ( -- combine date spine and aggregate for a day per organization between first and latest zendesk activity
    select
        {{ dbt_utils.generate_surrogate_key(['rods.date', 'rods.organization_id', 'rods.business_unit']) }} as unique_key,
        rods.date,
        rods.is_month_last_day_or_now,
        rods.organization_id,
        rods.business_unit,
        tmd.zd_tickets_created
    from
        ticket_org_date_spine as rods
        left join ticket_metrics_daily as tmd
            on
                rods.organization_id = tmd.organization_id
                and rods.date = tmd.date
                and rods.business_unit = tmd.business_unit
)

select *
from final
