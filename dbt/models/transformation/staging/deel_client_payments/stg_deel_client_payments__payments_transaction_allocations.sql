-- stg_deel_client_payments__payments_transaction_allocations

{{
  config(
    materialized = 'view',
    schema = 'deel_client_payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as payments_transaction_allocations_id,
        payments_transaction_id,
        resource_type,
        resource_id as invoice_id,
        external_resource_id,
        -- Strings
        reason,
        note,
        -- Numerics
        amount,
        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_client_payments_stream', 'payments_transaction_allocations') }}
    where "_meta/op" != 'd'
)

select * from final
