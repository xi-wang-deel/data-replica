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
    select
        *,
        coalesce(ticket_linked_organization_id::text, 'no_organization_attributed') as organization_id
    from {{ ref('int_zendesk_support_deel__daily_activity') }}
),

ticket_org_ranges as ( -- get start and end date per org - used in date spine
    select
        organization_id,
        business_unit,
        primary_product_code,
        min(d_date)::date as start_date,
        max(d_date)::date as end_date
    from zd_tickets_daily
    group by all
),

ticket_org_date_spine as ( -- create spine using start and end dates for each org
    select
        d.date,
        d.is_month_last_day_or_now,
        tor.organization_id,
        tor.business_unit,
        tor.primary_product_code
    from
        date_base as d
        inner join ticket_org_ranges as tor
            on d.date between tor.start_date and tor.end_date
),

ticket_metrics_daily as ( -- group by day and create zendesk KPI
    select
        d_date as date,
        organization_id,
        business_unit,
        primary_product_code,
        count(distinct iff(is_created = true, ticket_id, null)) as zd_tickets_created,
        count(distinct iff(is_first_escalated = true, ticket_id, null)) as zd_tickets_first_escalated,
        count(distinct iff(is_solved = true, ticket_id, null)) as zd_tickets_solved
    from zd_tickets_daily
    group by all
),

final as ( -- combine date spine and aggregate for a day per organization between first and latest zendesk ztdtivity
    select
        {{ dbt_utils.generate_surrogate_key(['rods.date', 'rods.organization_id', 'rods.business_unit', 'rods.primary_product_code']) }}
            as unique_key,
        rods.date,
        rods.is_month_last_day_or_now,
        rods.organization_id,
        rods.business_unit,
        rods.primary_product_code,
        tmd.zd_tickets_created,
        tmd.zd_tickets_first_escalated,
        tmd.zd_tickets_solved
    from
        ticket_org_date_spine as rods
        left join ticket_metrics_daily as tmd
            on
                rods.organization_id = tmd.organization_id
                and rods.date = tmd.date
                and rods.business_unit = tmd.business_unit
                and rods.primary_product_code = tmd.primary_product_code
)

select *
from final
