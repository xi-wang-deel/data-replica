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
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,
        deletedat::timestamp_tz as deleted_at,
        flow_published_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_public_stream', 'deposits') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
