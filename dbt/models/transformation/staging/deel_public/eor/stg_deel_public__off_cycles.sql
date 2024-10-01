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
        due,
        created_at,
        updated_at,
        deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'off_cycles') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
