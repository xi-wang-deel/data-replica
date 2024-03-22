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
        try_to_numeric(first_contentful_paint) / 1000.0 as first_contentful_paint_secs,
        try_to_numeric(largest_contentful_paint) / 1000.0 as largest_contentful_paint_secs,
        try_to_numeric(time_to_interactive) / 1000.0 as time_to_interactive_secs,
        try_to_numeric(total_blocking_time) / 1000.0 as total_blocking_time_secs,
        try_to_numeric(speedindex) / 1000.0 as speed_index_secs,
        try_to_numeric(cumulative_layout_shift) as cumulative_layout_shift,
        try_to_numeric(lighthouse_performance) as lighthouse_performance,
        cast(timestamp as timestamp) as created_at

    from raw.api.speedcurve
    where cast(timestamp as timestamp) >= '2023-03-07'
)

select * from final
