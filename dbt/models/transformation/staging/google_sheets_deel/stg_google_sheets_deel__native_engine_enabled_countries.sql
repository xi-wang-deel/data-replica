-- stg_google_sheets_deel__native_engine_enabled_countries.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        _row::string as row_id,

        -- Strings
        country::string as country_code,

        -- Numerics
        -- Booleans
        -- Dates
        enablement_date::date as enablement_date,
        -- Timestamps
        inserted_at::timestamp_ntz as record_inserted_at

        -- Semi-structured data

    from {{ source('google_sheets_inhouse_ingestion', 'native_engine_enabled_countries') }}
)

select *
from final
