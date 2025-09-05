-- stg_google_sheets_deel__ops_gsc_onb_watchman_schedule.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with final as (
    select
        -- Primary Key
        _row as onb_watchman_schedule_id,

        -- IDs

        -- Strings
        name as watchman_name,
        email as watchman_email,
        hour_from as schedule_start_time,
        hour_to as schedule_end_time,

        -- Numerics

        -- Booleans

        -- Dates
        date_from as schedule_start_date,
        date_to as schedule_end_date,

        -- Timestamps
        convert_timezone('UTC', timestamp_from_parts(date_from, to_time(hour_from))) as schedule_start_timestamp_utc,
        convert_timezone('UTC', timestamp_from_parts(date_to, to_time(hour_to))) as schedule_end_timestamp_utc,
        inserted_at as data_ingested_at

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'gsc_onb_watchman_schedule') }}
)

select *
from final
