-- int_contract_revenue_daily.sql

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

business_unit_revenue_mapping as ( -- todo: move business unit mapping to revenue table
    select *
    from {{ ref('business_unit_revenue_mapping') }}
),

revenues as ( -- get all revenues records
    select *
    from {{ ref('fact_revenues_base') }}
),

revenue_streams as ( -- import stream info
    select *
    from {{ ref('int_revenue_stream') }}
),

revenue_metrics_daily as ( -- group by day and list key revenue KPIs at contract level
    select
        coalesce(r.contract_id::int::text, 'no_contract_attributed') as contract_id,
        coalesce(r.organization_id::int::text, 'no_organization_attributed') as organization_id, -- todo: how do we handle this, move upstream?
        coalesce(burm.business_unit, 'n/a') as business_unit,
        r.revenue_date::date as revenue_date,
        sum(r.revenue_in_usd) as revenue_usd,
        sum(r.mrr_in_usd) as mrr_usd,
        sum(r.arr_in_usd) as arr_usd
    from
        revenues as r
        left join business_unit_revenue_mapping as burm
            on r.revenue_stream_id = burm.revenue_stream_id
    where
        r.revenue_date is not null
        and r.revenue_date::date <= current_date()
    group by 1, 2, 3, 4
),

final as ( -- combine date spine and key revenue metrics at contract level
    select
        {{ dbt_utils.generate_surrogate_key(['rods.date', 'rmd.organization_id', 'rmd.contract_id', 'rmd.business_unit']) }} as unique_key,
        rods.date,
        rods.is_month_last_day_or_now,
        rmd.organization_id,
        rmd.contract_id,
        rmd.business_unit,
        rmd.revenue_usd,
        rmd.mrr_usd,
        rmd.arr_usd
    from
        date_base as rods
        left join revenue_metrics_daily as rmd
            on rods.date = rmd.revenue_date
)

select *
from final
