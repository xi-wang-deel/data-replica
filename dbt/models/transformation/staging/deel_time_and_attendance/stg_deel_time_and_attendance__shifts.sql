-- stg_deel_time_and_attendance__shifts

{{
  config(
    materialized = 'view',
    schema = 'deel_time_and_attendance',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as shift_id,

        -- IDs
        client_legal_entity_id,
        payroll_legal_entity_id,
        source_id,
        shift_rate_id,
        contract_id,
        external_id,
        organization_id,

        -- Strings
        source,
        description,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _record_merged_at,

        -- Semi-structured data
        parse_json(summary::varchar) as summary,
        meta,
        flow_document,

        -- Other
        created_at,
        deleted_at,
        flow_published_at,
        updated_at,
        effective_date,
        shift_date

    from {{ source('time_and_attendance_time_and_attendance_stream', 'shifts') }}
    where deleted_at is null
)

select *
from final
