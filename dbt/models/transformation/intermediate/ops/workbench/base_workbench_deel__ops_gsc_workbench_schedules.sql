-- base_workbench_deel__ops_gsc_workbench_schedules.sql

{{ config(
    materialized = 'view',
    schema = 'ops',
    tags = ['daily']
) }}

with final as (
    select
        -- Primary Key
        gsc_workbench_schedule_id,

        -- IDs

        -- Strings
        agent_name,
        agent_email,
        schedule_name,
        schedule_start_time,
        schedule_end_time,

        -- Numerics

        -- Booleans

        -- Dates
        schedule_start_date,
        schedule_end_date,

        -- Timestamps
        schedule_start_timestamp_utc,
        schedule_end_timestamp_utc,
        data_ingested_at,

        -- Semi-structured data
        -- Keep the raw JSON object for downstream processing
        all_source_types_raw,
        
        -- Legacy field (keeping for transition period)
        workbench_source_types_legacy

        -- Other    

    from {{ ref('stg_google_sheets_deel__ops_gsc_workbench_schedules') }}
)

select *
from final
