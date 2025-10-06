-- stg_deel_treasury__liquidity_eom_snapshot_lock

{{
  config(
    materialized = 'view',
    unique_key = 'unique_key',
    schema = 'deel_treasury',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        _row as unique_key,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates
        month::date as month,
        snapshot_date_lock::date as snapshot_lock_date,

        -- Timestamps
        inserted_at::timestamp_tz as saved_at

        -- Semi-structured data

    from
        {{ source('google_sheets_inhouse_ingestion', 'liquidity_eom_snapshot_lock') }}
)

select *
from final
