-- int_deel_it_management_contracts_products.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with base_contracts as (
    -- Core contract data with organization and product context
    select * from {{ ref('int_deel_it_contracts_base') }}
),

management_contracts as (
    -- IT management service contract details (support, maintenance, etc.)
    select
        id as management_contract_id,
        variant_id as management_contract_variant_id,
        contract_id,
        organization_id as management_contract_organization_id,
        billing_entity_id as management_contract_billing_entity_id,
        hofy_subsidiary_id as management_contract_hofy_subsidiary_id,
        status as management_contract_status,
        management_contract_type,
        pending_on as management_contract_pending_at,
        created_at as management_contract_created_at,
        active_at as management_contract_active_at,
        cancelled_at as management_contract_cancelled_at,
        ended_at as management_contract_ended_at
    from {{ ref('stg_deel_it_public__management_contracts') }}
),

base_addons as (
    -- Service addons specific to management contracts (extended support, etc.)
    select * from {{ ref('int_deel_it_contract_addons_base') }}
    where management_contract_id is not null
),

store_reuse_contracts as (
    -- Store/reuse contract details for management contracts
    select * from {{ ref('int_deel_it_store_and_reuse_contracts_base') }}
),

variants as (
    select
        id as variant_id,
        product_name,
        product_brand,
        product_category,
        parent_product_category
    from {{ ref('int_deel_it_variants') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['mc.management_contract_id', 'ba.contract_addon_id', 'src.store_reuse_contract_id']) }} as unique_key,
        -- Core contract data (shared across all contract types)
        bc.contract_id,
        bc.organization_id,
        bc.deel_organization_id,
        bc.contract_type,
        bc.main_item_id,
        bc.rental_term,
        bc.created_at,
        bc.created_date,
        bc.current_user_id,
        bc.organization_name,
        bc.organization_status,

        -- Management contract specific details
        mc.management_contract_id,
        mc.management_contract_organization_id,
        mc.management_contract_variant_id,
        mc.management_contract_billing_entity_id,
        mc.management_contract_hofy_subsidiary_id,
        mc.management_contract_status,
        mc.management_contract_type,
        mc.management_contract_pending_at,
        mc.management_contract_created_at,
        mc.management_contract_active_at,
        mc.management_contract_cancelled_at,
        mc.management_contract_ended_at,

        -- Product information (from variants)
        v.product_name as management_contract_product_name,
        v.product_brand as management_contract_product_brand,
        v.product_category as management_contract_product_category,
        v.parent_product_category as management_contract_parent_product_category,

        -- Service addon details (extended support, premium features, etc.)
        ba.contract_addon_id,
        ba.addon_id,
        ba.addon_type,
        ba.addon_items,
        ba.addon_name,
        ba.is_premium,
        ba.payment_schema,
        ba.duration,
        ba.price_amount,
        ba.price_currency,
        ba.unit_price_amount,
        ba.unit_price_currency,
        ba.addon_active_at,
        ba.addon_end_at,
        ba.addon_master_name,
        ba.addon_master_is_premium,

        -- Store/reuse contract details (for management contracts with store/reuse feature)
        src.store_reuse_contract_id,
        src.country,
        src.is_main,
        src.collection_location,
        src.storage_monthly_fee_amount,
        src.storage_monthly_fee_currency,
        src.activation_fee_amount,
        src.activation_fee_currency,

        -- BYOD item storage details
        src.byod_item_storage_details_id,
        src.byod_order_item_id,
        src.byod_order_id,
        src.variant_id,
        src.grace_period_in_months,
        src.expected_quantity,
        src.received_quantity,
        src.storage_fee_amount,
        src.unit_purchase_price_amount,
        src.storage_fee_currency,
        src.unit_purchase_price_currency,
        src.item_created_at,
        src.item_updated_at

    from base_contracts as bc
        inner join management_contracts as mc
            on bc.contract_id = mc.contract_id
        left join base_addons as ba
            on mc.management_contract_id = ba.management_contract_id
        left join store_reuse_contracts as src
            on mc.management_contract_id = src.management_contract_id
        left join variants as v
            on mc.management_contract_variant_id = v.variant_id
)

select * from final
