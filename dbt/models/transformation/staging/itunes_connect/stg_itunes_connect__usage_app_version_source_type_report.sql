-- stg_itunes_connect__usage_app_version_source_type_report.sql

{{
  config(
    materialized = 'view',
    schema = 'itunes_connect',
    tags = ['hourly']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['date', 'source_type', 'app_version']) }} as unique_key,
        date::date as report_date,
        source_type,
        app_version,
        deletions
    from {{ source('itunes_connect', 'usage_app_version_source_type_report') }}
)

select *
from final
