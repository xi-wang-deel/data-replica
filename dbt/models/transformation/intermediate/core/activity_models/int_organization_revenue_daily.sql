-- int_organization_revenue_daily.sql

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
),

revenues as ( -- get all revenues records
    select *
    from {{ ref('int_contract_revenue_daily') }}
),

distinct_bu as (
    select distinct business_unit
    from revenues
),

revenue_org_ranges as ( -- get start and end date per org - used in date spine
    select
        organization_id,
        min(date)::date as start_date,
        max(date)::date as end_date
    from revenues
    group by 1
),

revenue_org_date_spine as ( -- create spine using start and end dates for each org
    select
        d.date,
        d.is_month_last_day_or_now,
        ror.organization_id,
        dbu.business_unit
    from
        date_base as d
        left join revenue_org_ranges as ror
            on d.date between ror.start_date and ror.end_date
        left join distinct_bu as dbu

),

revenue_metrics_daily as ( -- group by day and list key revenue KPIs at organization level
    select
        r.organization_id, --noqa
--         r.product_type,
        r.business_unit,
        r.date::date as date,
        -- core metrics
        round(sum(r.revenue_usd), 2) as revenue_usd,
        round(sum(r.mrr_usd), 2) as mrr_usd,
        round(sum(r.arr_usd), 2) as arr_usd
    from revenues as r
    group by 1, 2, 3
),

final as ( -- combine date spine and key revenue metrics at organization level
    select
        {{ dbt_utils.generate_surrogate_key(['rods.date', 'rods.organization_id', 'rods.business_unit']) }} as unique_key,
        rods.date,
        rods.is_month_last_day_or_now,
        rods.organization_id,
        rods.business_unit,

        rmd.revenue_usd,
        rmd.mrr_usd,
        rmd.arr_usd

    from
        revenue_org_date_spine as rods
        left join revenue_metrics_daily as rmd
            on
                rods.organization_id = rmd.organization_id
                and rods.date = rmd.date
                and rods.business_unit = rmd.business_unit
)

select *
from final
