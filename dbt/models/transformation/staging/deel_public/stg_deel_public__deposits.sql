-- stg_deel_public__deposits.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'deposit_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as deposit_id,
        eorcontractid as eor_contract_id,
        invoiceid as invoice_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates
        due as due_date,

        -- Timestamps
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_public', 'deposits') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
