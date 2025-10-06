-- stg_landing__deel_payroll_management__cycles.sql

{{
  config(
    materialized = 'view',
    unique_key = 'uuid',
    schema = 'deel_payroll_management',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        flow_document:_meta:uuid::string as uuid,
        id as cycle_id,
        calendar_id,
        group_id,

        -- Strings
        state,
        type,
        "_meta/op" as estuary_meta_operation,

        -- Numerics
        -- Booleans

        -- Dates
        "start"::date as cycle_start_date,
        "END"::date as cycle_end_date, --noqa

        -- Timestamps
        created_at::timestamp_ltz as created_at,
        updated_at::timestamp_ltz as updated_at,
        flow_published_at::timestamp_ltz as flow_published_at

        -- Semi-structured data

    from {{ source('landing__deel_payroll_management_stream', 'cycles') }}
)

select *
from final
