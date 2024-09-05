-- stg_google_play__stats_crashes_overview.sql

{{
  config(
    materialized = 'view',
    schema = 'google_play',
    tags = ['hourly']
  )
}}

with final as (
    select
        date::date as report_date,
        daily_crashes
    from {{ source('google_play', 'stats_crashes_overview') }}
)

select *
from final
