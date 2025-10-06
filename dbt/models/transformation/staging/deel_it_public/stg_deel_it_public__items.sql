-- stg_deel_it_public__items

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
        id_deprecated,
        serial_number,
        variant_id,
        received_on,
        status,
        grade,
        location,
        warehouse_id as assigned_warehouse_id,
        assigned_hofy_warehouse_bin_id,
        ownership,
        billing_entity_id,
        hofy_subsidiary_id,
        purchase_order_item_id,
        created_at,
        purchased_at,
        updated_at,
        usable_in_store_and_reuse,
        user_id as assigned_user_id,
        address_id,
        valuation_initial_cost_amount,
        valuation_initial_cost_currency,
        valuation_initial_cost_exchange_rate,
        valuation_current_value_amount,
        valuation_current_value_currency,
        clearance_quote_amount,
        clearance_quote_currency,
        clearance_value_amount,
        clearance_value_currency,
        'ITM-' || upper(left(id, 8)) as public_id,
        valuation_initial_cost_source,
        is_device_locked
    from {{ source('deelit_public_stream', 'items') }}
    --Remove deleted rows
    where "_meta/op" != 'd'

)

select *
from final
