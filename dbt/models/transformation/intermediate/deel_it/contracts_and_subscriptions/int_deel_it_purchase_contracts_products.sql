-- int_deel_it_purchase_contracts_products.sql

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

purchase_contracts as (
    -- Equipment purchase contract details (laptops, monitors, etc.)
    select
        id as purchase_contract_id,
        variant_id as purchase_contract_variant_id,
        contract_id,
        organization_id as purchase_contract_organization_id,
        billing_entity_id as purchase_contract_billing_entity_id,
        hofy_subsidiary_id as purchase_contract_hofy_subsidiary_id,
        status as purchase_contract_status,
        pending_on as purchase_contract_pending_on,
        purchased_on as purchase_contract_purchased_on,
        cancelled_on as purchase_contract_cancelled_on,
        created_at as purchase_contract_created_at
    from {{ ref('stg_deel_it_public__purchase_contracts') }}
),

base_addons as (
    -- Purchase addons specific to equipment contracts (warranty, accessories, etc.)
    select * from {{ ref('int_deel_it_contract_addons_base') }}
    where purchase_contract_id is not null
),

variants as (
    select
        id as variant_id,
        product_name,
        product_brand,
        product_category,
        parent_product_category,
        is_marketplace
    from {{ ref('int_deel_it_variants') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['pc.purchase_contract_id', 'ba.contract_addon_id']) }} as unique_key,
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

        -- Purchase contract specific details
        pc.purchase_contract_id,
        pc.purchase_contract_organization_id,
        pc.purchase_contract_variant_id,
        pc.purchase_contract_billing_entity_id,
        pc.purchase_contract_hofy_subsidiary_id,
        pc.purchase_contract_status,
        pc.purchase_contract_pending_on,
        pc.purchase_contract_purchased_on,
        pc.purchase_contract_cancelled_on,
        pc.purchase_contract_created_at,

        -- Product information (from variants)
        v.is_marketplace as purchase_contract_is_marketplace,
        v.product_name as purchase_contract_product_name,
        v.product_brand as purchase_contract_product_brand,
        v.product_category as purchase_contract_product_category,
        v.parent_product_category as purchase_contract_parent_product_category,

        -- Purchase addon details (warranty extensions, accessories, etc.)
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
        ba.addon_master_is_premium

    from base_contracts as bc
        inner join purchase_contracts as pc
            on bc.contract_id = pc.contract_id
        left join base_addons as ba
            on pc.purchase_contract_id = ba.purchase_contract_id
        left join variants as v
            on pc.purchase_contract_variant_id = v.variant_id
)

select * from final
