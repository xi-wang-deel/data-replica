-- stg_api__speedcurve.sql

{{
  config(
    materialized = 'view',
    schema = 'api',
    tags = ['daily']
  )
}}

with final as (
    select
        site_name,
        first_contentful_paint / 1000.0 as first_contentful_paint_secs,
        largest_contentful_paint / 1000.0 as largest_contentful_paint_secs,
        time_to_interactive / 1000.0 as time_to_interactive_secs,
        total_blocking_time / 1000.0 as total_blocking_time_secs,
        speedindex / 1000.0 as speed_index_secs,
        cumulative_layout_shift as cumulative_layout_shift,
        try_to_numeric(lighthouse_performance) as lighthouse_performance,
        cast(timestamp as timestamp) as created_at
    from {{ source('api', 'speedcurve') }}
    where cast(timestamp as timestamp) >= '2023-03-07'
)

select * from final

