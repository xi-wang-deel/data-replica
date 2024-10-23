-- fact_deel_it_rental_contracts.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with final as (

    select

        -- ids
        billing_entity_id,
        contract_id,
        contract_public_id,
        hofy_subsidiary_id,
        id,
        item_id,
        latest_assignment_id,
        latest_assignment_item_id,
        latest_assignment_user_id,
        organization_id,
        original_rental_contract_id,
        variant_id,

        -- strings
        billing_entity_name,
        bundle_type,
        contract_type,
        discount_reason,
        hofy_subsidiary_name,
        latest_assignment_item_ownership,
        latest_assignment_item_serial_number,
        latest_assignment_status,
        organization_name,
        parent_product_category,
        payment_schema,
        price_currency,
        procurement_currency,
        product_brand,
        product_category,
        product_name,
        resell_price_currency,
        rollover_price_currency,
        sku,
        status,
        store_and_reuse_status,
        terms_and_conditions_name,
        user_country_code,
        user_country_name,
        user_region,
        variant_style,

        -- numerics
        base_price_amount,
        cancellation_discount,
        country_multiplier,
        custom_discount,
        end_of_contract_cancellation_fee_amount,
        end_of_contract_purchase_fee_amount,
        expected_early_cancellation_fee,
        expected_end_of_contract_purchase_price,
        fx_rate_to_eur,
        fx_rate_to_gbp,
        fx_rate_to_usd,
        initial_rental_term,
        payment_schema_discount,
        price_amount,
        procurement_amount,
        remaining_months,
        rental_length,
        resell_price_amount,
        rollover_price,
        store_and_reuse_fee_amount,
        storefront_fee,
        unit_price_amount,

        -- booleans
        is_main,
        is_rental_contract_root,
        latest_assignment_is_loaner,
        latest_assignment_is_replacement,
        store_and_reuse_is_child,
        user_region_is_core,
        was_ended_early,

        -- dates
        active_on,
        billing_end_date,
        billing_start_date,
        contract_created_at,
        contract_created_date,
        created_date,
        ended_on,
        expected_ended_on,
        pending_on

    from {{ ref('stg_hofy_s3__rental_contracts') }}

)

select * from final
