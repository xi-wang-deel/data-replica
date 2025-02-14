--stg_deel_payments__payment_requests.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as payment_request_id,
        client_ref,
        payment_package_id,
        beneficiary_id,
        method_uuid,
        aggregated_to,
        -- Strings
        method_client_ref,
        source_country,
        currency,
        status,
        payout_type,
        payer,
        -- Numerics
        amount,
        -- Booleans
        is_aggregated,
        -- Dates

        -- Timestamps
        due_date,
        created_at,
        updated_at,
        _fivetran_synced,
        -- Semi-structured data
        data

    from {{ source('deel_payments', 'payment_requests') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
