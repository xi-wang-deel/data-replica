-- stg_google_play__stats_installs_overview.sql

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
        install_events,
        uninstall_events,
        update_events
    from {{ source('google_play', 'stats_installs_overview') }}
)

select *
from final
