-- stg_deel_it_public__orders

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
        'ORD-' || upper(left(id, 8)) as public_id,
        status,
        user_id,
        created_by,
        created_at,
        decision_by,
        decision_at,
        updated_by,
        updated_at,
        delivery_address_id,
        residence_address_id,
        delivery_fee_amount,
        delivery_fee_currency,
        express_delivery_fee_amount,
        express_delivery_fee_currency,
        auto_approved,
        note,
        is_manager_order,
        temp_generated_field
    from {{ source('deelit_public_stream', 'orders') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'
)

select *
from final
