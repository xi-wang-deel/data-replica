-- int_organization_revenue_daily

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

revenues as ( -- get all revenues records
    select *
    from {{ ref('int_contract_revenue_daily') }}
),

revenue_org_ranges as ( -- get start and end date per org - used in date spine
    select
        organization_id,
        business_unit,
        primary_product_code,
        min(date)::date as start_date,
        max(date)::date as end_date
    from revenues
    group by all
),

revenue_org_date_spine as ( -- create spine using start and end dates for each org
    select
        d.date,
        d.is_month_last_day_or_now,
        ror.organization_id,
        ror.business_unit,
        ror.primary_product_code
    from
        date_base as d
        inner join revenue_org_ranges as ror
            on d.date between ror.start_date and ror.end_date
),

revenue_metrics_daily as ( -- group by day and list key revenue KPIs at organization level
    select
        r.organization_id,
        r.business_unit,
        r.primary_product_code,
        r.date::date as date,
        sum(r.saas_revenue_usd) as saas_revenue_usd,
        sum(r.revenue_usd) as revenue_usd,
        sum(r.mrr_usd) as mrr_usd,
        sum(r.arr_usd) as arr_usd
    from revenues as r
    group by all
),

final as ( -- combine date spine and key revenue metrics at organization level
    select
        {{ dbt_utils.generate_surrogate_key(['rods.date', 'rods.organization_id', 'rods.business_unit', 'rods.primary_product_code']) }}
            as unique_key,
        rods.date,
        rods.is_month_last_day_or_now,
        rods.organization_id,
        rods.business_unit,
        rods.primary_product_code,
        round(rmd.saas_revenue_usd, 2) as saas_revenue_usd,
        round(rmd.revenue_usd, 2) as revenue_usd,
        round(rmd.mrr_usd, 2) as mrr_usd,
        round(rmd.arr_usd, 2) as arr_usd
    from
        revenue_org_date_spine as rods
        left join revenue_metrics_daily as rmd
            on
                rods.organization_id = rmd.organization_id
                and rods.date = rmd.date
                and rods.business_unit = rmd.business_unit
                and rods.primary_product_code = rmd.primary_product_code
)

select *
from final
