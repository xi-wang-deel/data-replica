-- stg_deel_it_public__rental_contracts

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        billing_entity_id,
        contract_id,
        rental_length,
        active_on,
        rollover_on,
        shipping_from_address_id,
        country_multiplier,
        base_price_amount,
        parent_rental_contract_id,
        discount_reason,
        id,
        store_and_reuse_collection_created_by,
        price_currency,
        ended_on,
        store_and_reuse_fee_currency,
        is_redistributable_or_reusable,
        price_amount,
        created_by,
        store_and_reuse_status,
        contract_type,
        store_and_reuse_fee_amount,
        is_main,
        organization_id,
        updated_by,
        resell_price_amount,
        pending_on,
        billing_to_address_id,
        status,
        payment_schema,
        created_at,
        resell_price_currency,
        variant_id,
        updated_at,
        base_price_currency,
        store_and_reuse_collect_to_location,
        storefront_fee,
        hofy_subsidiary_id,
        store_and_reuse_delivery_created_by,
        status_updated_at,
        custom_discount,
        ending_on,
        cancelled_on,
        store_and_reuse_stored_on,
        store_and_reuse_deliver_from_location,
        store_and_reuse_is_child,
        original_variant_id,
        unit_price_currency,
        payment_schema_discount,
        unit_price_amount,
        end_of_contract_purchase_fee_amount,
        end_of_contract_purchase_fee_currency,
        end_of_contract_cancellation_fee_amount,
        end_of_contract_cancellation_fee_currency,
        executed_contract_end_option,
        cancellation_discount / 100 as cancellation_discount

    from {{ source('deelit_public_stream', 'rental_contracts') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'
)

select *
from final
