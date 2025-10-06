-- stg_deel_public__off_cycles.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as eor_off_cycle_id,
        contract_id,
        invoice_id,
        payroll_event_external_id,

        -- Strings
        type,
        status,
        invoice_type,

        -- Numerics
        -- Booleans
        upfront_adjustment_invoice as has_upfront_adjustment_invoice,
        is_eor_odp_termination,
        -- Dates
        -- Timestamps
        due::timestamp_tz as due,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at,
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_public_stream', 'off_cycles') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
