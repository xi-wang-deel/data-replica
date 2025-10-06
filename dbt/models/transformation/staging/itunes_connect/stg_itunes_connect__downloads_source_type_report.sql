-- stg_itunes_connect__downloads_source_type_report.sql

{{
  config(
    materialized = 'view',
    schema = 'itunes_connect',
    tags = ['hourly']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['date', 'source_type', 'device']) }} as unique_key,
        date::date as report_date,
        source_type,
        device,
        first_time_downloads,
        redownloads,
        total_downloads
    from {{ source('itunes_connect', 'downloads_source_type_device_report') }}
)

select *
from final
