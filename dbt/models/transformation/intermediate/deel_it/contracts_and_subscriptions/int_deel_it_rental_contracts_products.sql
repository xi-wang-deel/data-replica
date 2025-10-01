-- int_deel_it_rental_contracts_products.sql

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

rental_contracts as (
    -- Equipment rental contract details (laptops, monitors, etc.)
    select
        id as rental_contract_id,
        variant_id as rental_contract_variant_id,
        contract_id,
        parent_rental_contract_id,
        organization_id as rental_contract_organization_id,
        billing_entity_id as rental_contract_billing_entity_id,
        hofy_subsidiary_id as rental_contract_hofy_subsidiary_id,
        status as rental_contract_status,
        store_and_reuse_stored_on as rental_contract_store_and_reuse_stored_on,
        active_on as rental_contract_active_on,
        pending_on as rental_contract_pending_on,
        cancelled_on as rental_contract_cancelled_on,
        ended_on as rental_contract_ended_on,
        ending_on as rental_contract_ending_on,
        rollover_on as rental_contract_rollover_on,
        created_at as rental_contract_created_at,
        executed_contract_end_option as rental_contract_executed_contract_end_option
    from {{ ref('stg_deel_it_public__rental_contracts') }}
),

base_addons as (
    -- Rental addons specific to equipment contracts (insurance, maintenance, etc.)
    select * from {{ ref('int_deel_it_contract_addons_base') }}
    where rental_contract_id is not null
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
    -- Join current contract addons only
    select
        {{ dbt_utils.generate_surrogate_key(['rc.rental_contract_id', 'ba.contract_addon_id']) }} as unique_key,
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

        -- Rental contract specific details
        rc.rental_contract_id,
        rc.rental_contract_organization_id,
        rc.rental_contract_variant_id,
        rc.rental_contract_billing_entity_id,
        rc.rental_contract_hofy_subsidiary_id,
        rc.rental_contract_status,
        rc.rental_contract_active_on,
        rc.rental_contract_pending_on,
        rc.rental_contract_cancelled_on,
        rc.rental_contract_ended_on,
        rc.rental_contract_ending_on,
        rc.rental_contract_rollover_on,
        rc.rental_contract_created_at,
        rc.rental_contract_store_and_reuse_stored_on,
        rc.rental_contract_executed_contract_end_option,
        rc.parent_rental_contract_id,

        -- Product information (from variants)
        v.product_name as rental_contract_product_name,
        v.product_brand as rental_contract_product_brand,
        v.product_category as rental_contract_product_category,
        v.parent_product_category as rental_contract_parent_product_category,

        -- Addon data - current contract addons only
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
        inner join rental_contracts as rc
            on bc.contract_id = rc.contract_id
        left join base_addons as ba
            on rc.rental_contract_id = ba.rental_contract_id
        left join variants as v
            on rc.rental_contract_variant_id = v.variant_id
)

select * from final
