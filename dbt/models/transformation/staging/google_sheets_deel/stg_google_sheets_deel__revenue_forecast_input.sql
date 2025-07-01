-- stg_google_sheets_deel__revenue_forecast_input.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with final as (
    select
        _row::number as row_id,
        month,
        to_date(month || '-01', 'YYYY-MM-DD') as reporting_month,
        revenue_stream,
        nullif(replace(replace(internal_target, '$', ''), ',', ''), '')::float as internal_target,
        nullif(replace(replace(bod_target, '$', ''), ',', ''), '')::float as bod_target,
        inserted_at::timestamp_tz as data_ingested_at
    from {{ source('google_sheets_inhouse_ingestion', 'revenue_forecast_input') }}
)

select *
from final
