-- stg_itunes_connect__crashes_app_version_device_report.sql

{{
  config(
    materialized = 'view',
    schema = 'itunes_connect',
    tags = ['hourly']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['date', 'device', 'app_version']) }} as unique_key,
        date::date as report_date,
        device,
        app_version,
        crashes
    from {{ source('itunes_connect', 'crashes_app_version_device_report') }}
)

select *
from final
