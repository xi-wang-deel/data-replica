-- stg_deel_employment__global_ledger_log_cycles.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        global_ledger_log_id,
        cycle_external_id as payroll_event_id,

        -- strings

        -- numerics
        -- booleans
        -- dates

        -- timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_employment_stream', 'global_ledger_log_cycles') }}
    where
        "_meta/op" != 'd'
)

select *
from final
