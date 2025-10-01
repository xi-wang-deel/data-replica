-- int_deel_it_store_and_reuse_contracts_base.sql
-- Base model for store and reuse operations
-- Links to management contracts but focuses on item lifecycle

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with store_reuse_contracts as (
    -- Store and reuse contract details
    select
        id as store_reuse_contract_id,
        management_contract_id,
        country,
        is_main,
        collection_location,
        storage_monthly_fee_amount,
        storage_monthly_fee_currency,
        activation_fee_amount,
        activation_fee_currency
    from {{ ref('stg_deel_it_public__store_and_reuse_contract_details') }}
),

byod_item_storage as (
    -- BYOD item storage details
    select
        byod_item_storage_details_id,
        byod_order_item_id,
        store_and_reuse_contract_detail_id
    from {{ ref('stg_deel_it_public__byod_item_storage_details') }}
),

byod_order_items as (
    -- BYOD order items with details
    select
        byod_order_item_id,
        byod_order_id,
        variant_id,
        grace_period_in_months,
        expected_quantity,
        received_quantity,
        storage_fee_amount,
        unit_purchase_price_amount,
        storage_fee_currency,
        unit_purchase_price_currency,
        created_at,
        updated_at
    from {{ ref('stg_deel_it_public__byod_order_items') }}
),

management_contracts as (
    -- Get management contract context
    select
        id as management_contract_id,
        contract_id,
        organization_id,
        status as management_status,
        management_contract_type,
        created_at as management_created_at
    from {{ ref('stg_deel_it_public__management_contracts') }}
),

final as (
    select
        -- Store/Reuse Contract Details
        src.store_reuse_contract_id,
        src.management_contract_id,
        src.country,
        src.is_main,
        src.collection_location,
        src.storage_monthly_fee_amount,
        src.storage_monthly_fee_currency,
        src.activation_fee_amount,
        src.activation_fee_currency,

        -- Management Contract Context
        mc.contract_id,
        mc.organization_id,
        mc.management_status,
        mc.management_contract_type,
        mc.management_created_at,

        -- BYOD Item Storage Details
        bis.byod_item_storage_details_id,
        bis.byod_order_item_id,

        -- BYOD Order Item Details
        boi.byod_order_id,
        boi.variant_id,
        boi.grace_period_in_months,
        boi.expected_quantity,
        boi.received_quantity,
        boi.storage_fee_amount,
        boi.unit_purchase_price_amount,
        boi.storage_fee_currency,
        boi.unit_purchase_price_currency,
        boi.created_at as item_created_at,
        boi.updated_at as item_updated_at,

        -- Unique key for testing
        {{ dbt_utils.generate_surrogate_key(['src.store_reuse_contract_id', 'bis.byod_item_storage_details_id']) }} as unique_key

    from store_reuse_contracts as src
        left join management_contracts as mc
            on src.management_contract_id = mc.management_contract_id
        left join byod_item_storage as bis
            on src.store_reuse_contract_id = bis.store_and_reuse_contract_detail_id
        left join byod_order_items as boi
            on bis.byod_order_item_id = boi.byod_order_item_id
)

select * from final
