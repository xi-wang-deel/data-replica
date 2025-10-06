-- stg_deel_it_public__order_items

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id,
        order_id,
        status,
        status_updated_at,
        is_approved,
        created_by,
        created_at,
        updated_by,
        updated_at,
        variant_id,
        rental_term,
        assignment_id,
        acquisition_type,
        budget_amount,
        budget_currency,
        payment_schema,
        service_bundle_id,
        service_payment_schema,
        warranty_bundle_id,
        warranty_payment_schema,
        express_delivery_requested
    from {{ source('deelit_public_stream', 'order_items') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'
)

select *
from final
