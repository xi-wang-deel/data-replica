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

-- Transform revenue for easier use - need to be moved to a revenue model in transformations - see above -- Todo item(s)
revenues_transformed as (
    select
        r.*,
        r.contract_id::int as contract_id_int,
        burm.business_unit, -- todo: move business unit mapping to revenue table
        iff(rs.is_mrr = true, r.revenue_in_usd, 0) as mrr_in_usd, -- Todo: move revenue calcs for mrr and arr to transformation
        iff(rs.is_arr = true, r.revenue_in_usd * 12, 0) as arr_in_usd
    from
        revenues as r
        left join revenue_streams as rs
            on r.revenue_stream_id = rs.revenue_stream_id
        left join business_unit_revenue_mapping as burm
            on r.revenue_stream_id = burm.revenue_stream_id
),

revenue_metrics_daily as ( -- group by day and list key revenue KPIs at contract level
    select
        coalesce(r.contract_id_int::int::text, 'no_contract_attributed') as contract_id,
        coalesce(r.organization_id::int::text, 'no_organization_attributed') as organization_id, -- todo: how do we handle this, move upstream?
        r.business_unit,
        r.revenue_date::date as revenue_date,
        sum(r.revenue_in_usd) as revenue_usd,
        sum(r.mrr_in_usd) as mrr_usd,
        sum(r.arr_in_usd) as arr_usd
    from revenues_transformed as r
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
