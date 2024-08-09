--int_revenue_service_parallel_check.sql
{{
  config(
    materialized = 'view',
    schema = 'revenue',
    tags = ['hourly', 'revenue'],
    enabled = false
  )
}}

with fr_data as (
    -- change grain to stream_id + invoice + date
    select
        'fact_revenues' as source,
        revenue_stream_id,
        invoice_id,
        date_trunc(day, revenue_date) as revenue_date,
        sum(revenue_in_usd) as invoice_revenue
    from {{ ref('fact_revenues_base') }}
    where
        date_trunc(month, revenue_date) >= '2023-12-01' -- using december as a start point for the comparisons
    group by 1, 2, 3, 4
),

rs_data as (
    -- same grain change
    select
        'revenue_service' as source,
        revenue_stream_id,
        invoice_id,
        date_trunc(day, finance_recognition_date) as revenue_date,
        sum(revenue_in_usd) as invoice_revenue
    from {{ ref('stg_deel_revenue__revenue_service_entries') }}
    where
        date_trunc(month, finance_recognition_date) >= '2023-12-01'
        and recognition_type = 'FINANCE'
    group by 1, 2, 3, 4
),

rev_union as (
    select * from fr_data
    union all
    select * from rs_data
),

match_base as (
-- if the grain is found in 'both' sources, or just fact_revenues / revenue_service
    select
        revenue_stream_id,
        invoice_id,
        revenue_date,
        iff(count(invoice_revenue) = 2, 'both', max(source)) as source
    from rev_union
    group by 1, 2, 3
),

final as (
-- enrich with data from each source
    select
        {{ dbt_utils.generate_surrogate_key(['mb.revenue_stream_id', 'mb.invoice_id', 'mb.revenue_date']) }} as revenue_unique_key,
        mb.revenue_stream_id,
        mb.invoice_id,
        mb.revenue_date,
        mb.source,
        -- revenues
        fr_data.invoice_revenue as revenue_fr,
        rs_data.invoice_revenue as revenue_rs,
        coalesce(revenue_fr, 0) - coalesce(revenue_rs, 0) as revenue_delta,
        abs(revenue_delta) < 0.05 as revenue_match, -- because of FX rounding, I put in 5 cents as the threshold
        coalesce(revenue_fr, revenue_rs) as revenue_estimate

    from match_base as mb
    -- join original fr and rs tables with (revenue_stream_id + invoice_id + revenue_date)
    -- this is to get the revenue figures
    -- filled nulls with -999 just to match them
        left join fr_data
            on
                mb.revenue_stream_id = fr_data.revenue_stream_id
                and coalesce(mb.invoice_id, -999) = coalesce(fr_data.invoice_id, -999)
                and mb.revenue_date = fr_data.revenue_date
        left join rs_data on
            mb.revenue_stream_id = rs_data.revenue_stream_id
            and coalesce(mb.invoice_id, -999) = coalesce(rs_data.invoice_id, -999)
            and mb.revenue_date = rs_data.revenue_date
)

select * from final
