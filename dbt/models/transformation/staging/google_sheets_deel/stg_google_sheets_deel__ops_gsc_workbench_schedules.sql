-- stg_google_sheets_deel__ops_gsc_workbench_schedules.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with final as (
    select
        -- Primary Key
        _row as gsc_workbench_schedule_id,

        -- IDs

        -- Strings
        agent_name as agent_name,
        agent_email as agent_email,
        schedule_name,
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
        inserted_at as data_ingested_at,

        -- Semi-structured data
        -- Extract schedule-specific source types from the centralized ALL_SOURCE_TYPES configuration
        -- This field contains source type configs for ALL schedules, so we filter to only this schedule's types
        try_parse_json(all_source_types) as all_source_types_raw,
        
        -- Legacy field (keeping for transition period)
        try_parse_json(workbench_source_type) as workbench_source_types_legacy

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'gsc_onb_watchman_schedule') }}
)

select *
from final
