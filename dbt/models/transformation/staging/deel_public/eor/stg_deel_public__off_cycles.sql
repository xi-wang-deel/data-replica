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
        id as eor_off_cycle_id,
        contract_id,
        invoice_id,
        type,
        status,
        invoice_type,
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
