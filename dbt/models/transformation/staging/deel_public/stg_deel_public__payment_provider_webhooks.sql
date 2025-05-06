-- stg_deel_public__payment_provider_webhooks

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as payment_provider_webhook_id,
        -- IDs
        provider,
        idempotency_key,
        
        invoice_id,

        -- Strings
        rejection_reason,
        payload['type']::text as payload_type,
        payload['action']::text as payload_action,
        payload['status']::text as payload_status,
        payload['details']['reason_code']::text as failure_reason_code,
        payload['details']['description']::text as failure_description,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced,
        processed_at,
        created_at,
        updated_at,

        -- Semi-structured data
        payload

        -- Other

    from {{ source('deel_public', 'payment_provider_webhooks') }}
    where _fivetran_deleted = false
)

select *
from final
where invoice_id is not null -- filtering null invoices that show up in raw
