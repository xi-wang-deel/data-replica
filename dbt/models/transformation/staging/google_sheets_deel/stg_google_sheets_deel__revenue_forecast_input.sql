-- stg_google_sheets_deel__revenue_forecast_input.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with final as (
    select
        _row as row_id,
        month,
        to_date(month || '-01', 'YYYY-MM-DD') as reporting_month,
        revenue_stream,
        internal_target,
        bod_target,
        _fivetran_synced as data_ingested_at
    from {{ source('google_sheets', 'revenue_forecast_input') }}
)

select *
from final
