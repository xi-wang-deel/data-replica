{{
  config(
    materialized = 'view',
    schema = 'api',
    tags = ['daily']
  )
}}

select
    site_name,
    first_contentful_paint,
    largest_contentful_paint,
    time_to_interactive,
    total_blocking_time,
    cumulative_layout_shift,
    speedindex as speed_index,
    timestamp as created_at
from {{ source('api', 'speedcurve') }}
