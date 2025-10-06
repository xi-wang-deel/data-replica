-- stg_google_sheets_deel__true_up_exceptions

{{
  config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        _row as unique_key,

        -- IDs
        organization_id,

        -- Strings
        organization_name,
        comments,
        start_date::text as start_date_raw,
        end_date::text as end_date_raw,

        -- Numerics

        -- Booleans

        -- Dates
        try_to_date(start_date_raw) as start_date,
        try_to_date(end_date_raw) as end_date,

        -- Timestamps
        inserted_at

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'true_up_exceptions') }}
)

select *
from final
