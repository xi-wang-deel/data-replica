-- int_organization_revenue_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

-- Todo: move revenue calcs for mrr and arr to transformation
-- Todo: create proper categorization of revenue for KPI metrics

with date_base as ( -- import date values for date spine
    select
        date,
        is_month_last_day_or_now
    from {{ ref('dim_date') }}
),

revenues as ( -- get all revenues records
    select *
    from {{ ref('fact_revenues_base') }}
),

revenue_streams as ( -- import stream info
    select *
    from {{ ref('int_revenue_stream') }}
),

revenue_org_ranges as ( -- get start and end date per org - used in date spine
    select
        organization_id,
        min(revenue_date)::date as start_date,
        max(revenue_date)::date as end_date
    from revenues
    group by 1
),

revenue_org_date_spine as ( -- create spine using start and end dates for each org
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'ror.organization_id']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        ror.organization_id
    from
        date_base as d
        left join revenue_org_ranges as ror
            on d.date between ror.start_date and ror.end_date
),

-- Transform revenue for easier use - need to be moved to a revenue model in transformations - see above -- Todo item(s)
revenues_transformed as (
    select
        r.*,
        date_trunc(day, r.revenue_date) as revenue_day,
        iff(rs.is_mrr = true, r.revenue_in_usd, 0) as mrr_in_usd,
        iff(rs.is_arr = true, r.revenue_in_usd * 12, 0) as arr_in_usd,
        case
            when rs.revenue_category = 'EOR' then 'eor'
            when rs.revenue_category = 'Contractor fees' then 'contractor'
            when rs.revenue_category = 'Deel shield' then 'shield'
            when rs.revenue_category = 'Equipment' then 'equipment'
            when rs.revenue_category = 'DPA Agreement' then 'dpa'
            when rs.revenue_category = 'Premium' then 'premium'
            else 'other'
        end as revenue_category_transformed
        -- MRR
    from
        revenues as r
        left join revenue_streams as rs
            on r.revenue_stream_id = rs.revenue_stream_id
),

revenue_metrics_daily as ( -- group by day and list key revenue KPIs at organization level
    select
        {{ dbt_utils.generate_surrogate_key(['r.revenue_day', 'r.organization_id']) }} as unique_key,
        r.organization_id, --noqa
        r.revenue_date::date as date,
        -- core metrics
        round(sum(r.revenue_in_usd), 2) as revenue_usd,
        round(sum(r.mrr_in_usd), 2) as mrr_usd,
        round(sum(r.arr_in_usd), 2) as arr_usd,
        -- revenue
        round(sum(iff(r.revenue_category_transformed = 'eor', r.revenue_in_usd, 0)), 2) as eor_revenue_usd,
        round(sum(iff(r.revenue_category_transformed = 'contractor', r.revenue_in_usd, 0)), 2) as contractor_revenue_usd,
        round(sum(iff(r.revenue_category_transformed = 'shield', r.revenue_in_usd, 0)), 2) as shield_revenue_usd,
        round(sum(iff(r.revenue_category_transformed = 'equipment', r.revenue_in_usd, 0)), 2) as equipment_revenue_usd,
        round(sum(iff(r.revenue_category_transformed = 'dpa', r.revenue_in_usd, 0)), 2) as dpa_revenue_usd,
        round(sum(iff(r.revenue_category_transformed = 'premium', r.revenue_in_usd, 0)), 2) as premium_revenue_usd,
        round(sum(iff(r.revenue_category_transformed = 'other', r.revenue_in_usd, 0)), 2) as other_revenue_usd,
        -- MRR
        round(sum(iff(r.revenue_category_transformed = 'eor', r.mrr_in_usd, 0)), 2) as eor_mrr_usd,
        round(sum(iff(r.revenue_category_transformed = 'contractor', r.mrr_in_usd, 0)), 2) as contractor_mrr_usd,
        round(sum(iff(r.revenue_category_transformed = 'shield', r.mrr_in_usd, 0)), 2) as shield_mrr_usd,
        round(sum(iff(r.revenue_category_transformed not in ('eor', 'contractor', 'shield'), r.mrr_in_usd, 0)), 2) as other_mrr_usd,
        -- ARR
        round(sum(iff(r.revenue_category_transformed = 'eor', r.arr_in_usd, 0)), 2) as eor_arr_usd,
        round(sum(iff(r.revenue_category_transformed = 'contractor', r.arr_in_usd, 0)), 2) as contractor_arr_usd,
        round(sum(iff(r.revenue_category_transformed = 'shield', r.arr_in_usd, 0)), 2) as shield_arr_usd,
        round(sum(iff(r.revenue_category_transformed not in ('eor', 'contractor', 'shield'), r.arr_in_usd, 0)), 2) as other_arr_usd

    from revenues_transformed as r
    group by 1, 2, 3
),

final as ( -- combine date spine and key revenue metrics at organization level
    select
        rods.unique_key,
        rods.date,
        rods.is_month_last_day_or_now,
        rods.organization_id,

        rmd.revenue_usd,
        rmd.mrr_usd,
        rmd.arr_usd,

        -- revenue
        rmd.eor_revenue_usd,
        rmd.contractor_revenue_usd,
        rmd.shield_revenue_usd,
        rmd.equipment_revenue_usd,
        rmd.dpa_revenue_usd,
        rmd.premium_revenue_usd,
        rmd.other_revenue_usd,

        -- MRR
        rmd.eor_mrr_usd,
        rmd.contractor_mrr_usd,
        rmd.shield_mrr_usd,
        rmd.other_mrr_usd,

        -- ARR
        rmd.eor_arr_usd,
        rmd.contractor_arr_usd,
        rmd.shield_arr_usd,
        rmd.other_arr_usd

    from
        revenue_org_date_spine as rods
        left join revenue_metrics_daily as rmd
            on rods.unique_key = rmd.unique_key
)

select *
from final
