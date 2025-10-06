-- stg_deel_it_public__item_events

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
        previous_item_event_id,
        status,
        created_at,
        updated_at,
        type as item_event_type,
        item_id,
        assigned_user_id,
        item_status,
        ownership,
        location,
        initial_cost_from_currency,
        initial_cost_exchange_rate,
        initial_cost_amount,
        initial_cost_currency,
        current_value_amount,
        current_value_currency,
        journal_id,
        transaction_id,
        hofy_subsidiary_id,
        purchase_order_item_id,
        supplier_bill_line_item_id,
        assigned_warehouse_id,
        error_reason,
        applied_rule
    from {{ source('deelit_public_stream', 'item_events') }}
    --Remove deleted rows
    where "_meta/op" != 'd'

)

select *
from final
