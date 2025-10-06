-- fact_deel_it_rental_contracts.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily'],
) }}

with raw_rental_contracts as (

    select *
    from {{ ref('int_deel_it_rental_contracts') }}

),

addresses as (

    select
        id,
        country_code,
        country_name,
        region,
        is_core
    from {{ ref('int_deel_it_addresses') }}

),

organizations as (

    select
        id,
        name as organization_name
    from {{ ref('stg_deel_it_public__organizations') }}

),

billing_entities as (

    select
        id,
        billing_entity_name
    from {{ ref('stg_deel_it_public__billing_entities') }}

),

hofy_subsidiaries as (

    select
        id,
        hofy_subsidiary_name,
        located_in
    from {{ ref('stg_deel_it_public__hofy_subsidiaries') }}

),

fx_rates_to_gbp as (

    select
        apply_on,
        from_currency,
        rate
    from {{ ref('int_deel_it_fx_spine') }}
    where to_currency = 'GBP'

),

fx_rates_to_usd as (

    select
        apply_on,
        from_currency,
        rate
    from {{ ref('int_deel_it_fx_spine') }}
    where to_currency = 'USD'

),

fx_rates_to_eur as (

    select
        apply_on,
        from_currency,
        rate
    from {{ ref('int_deel_it_fx_spine') }}
    where to_currency = 'EUR'

),

rental_contracts as (

    select
        raw_rental_contracts.id,
        raw_rental_contracts.original_rental_contract_id,
        raw_rental_contracts.is_rental_contract_root,
        raw_rental_contracts.contract_type,
        raw_rental_contracts.bundle_type,
        raw_rental_contracts.contract_id,
        raw_rental_contracts.contract_public_id,
        raw_rental_contracts.status,
        raw_rental_contracts.created_date,
        raw_rental_contracts.pending_on,
        raw_rental_contracts.active_on,
        raw_rental_contracts.billing_start_date,
        raw_rental_contracts.billing_end_date,
        raw_rental_contracts.remaining_months,
        raw_rental_contracts.expected_ended_on,
        raw_rental_contracts.ended_on,
        raw_rental_contracts.was_ended_early,
        raw_rental_contracts.country_multiplier,
        raw_rental_contracts.initial_rental_term,
        raw_rental_contracts.rental_length,
        raw_rental_contracts.procurement_amount,
        raw_rental_contracts.procurement_currency,
        raw_rental_contracts.base_price_amount,
        raw_rental_contracts.unit_price_amount,
        raw_rental_contracts.price_amount,
        raw_rental_contracts.price_currency,
        raw_rental_contracts.resell_price_amount,
        raw_rental_contracts.resell_price_currency,
        raw_rental_contracts.end_of_contract_cancellation_fee_amount,
        raw_rental_contracts.end_of_contract_purchase_fee_amount,
        raw_rental_contracts.organization_id,
        organizations.organization_name,
        raw_rental_contracts.is_main,
        raw_rental_contracts.storefront_fee,
        raw_rental_contracts.payment_schema,
        raw_rental_contracts.payment_schema_discount,
        raw_rental_contracts.custom_discount,
        raw_rental_contracts.discount_reason,
        raw_rental_contracts.store_and_reuse_fee_amount,
        raw_rental_contracts.store_and_reuse_status,
        raw_rental_contracts.store_and_reuse_is_child,
        raw_rental_contracts.store_and_reuse_collect_to_location,
        raw_rental_contracts.contract_created_at,
        raw_rental_contracts.contract_created_date,
        raw_rental_contracts.terms_and_conditions_name,
        raw_rental_contracts.procured_item_id as item_id,
        raw_rental_contracts.variant_id,
        raw_rental_contracts.sku,
        raw_rental_contracts.variant_style,
        raw_rental_contracts.product_name,
        raw_rental_contracts.product_brand,
        raw_rental_contracts.product_category,
        raw_rental_contracts.parent_product_category,
        addresses.country_code as user_country_code,
        addresses.country_name as user_country_name,
        addresses.region as user_region,
        addresses.is_core as user_region_is_core,
        billing_entities.id as billing_entity_id,
        billing_entities.billing_entity_name,
        hofy_subsidiaries.id as hofy_subsidiary_id,
        hofy_subsidiaries.hofy_subsidiary_name,
        fx_rates_to_gbp.rate as fx_rate_to_gbp,
        fx_rates_to_usd.rate as fx_rate_to_usd,
        fx_rates_to_eur.rate as fx_rate_to_eur,
        raw_rental_contracts.latest_assignment_id,
        raw_rental_contracts.latest_assignment_item_id,
        raw_rental_contracts.latest_assignment_item_serial_number,
        raw_rental_contracts.latest_assignment_item_ownership,
        raw_rental_contracts.latest_assignment_user_id,
        raw_rental_contracts.latest_assignment_status,
        raw_rental_contracts.latest_assignment_is_loaner,
        raw_rental_contracts.latest_assignment_is_replacement,
        raw_rental_contracts.rollover_price,
        raw_rental_contracts.rollover_price_currency,
        raw_rental_contracts.expected_early_cancellation_fee,
        raw_rental_contracts.expected_end_of_contract_purchase_price,
        raw_rental_contracts.cancellation_discount
    from raw_rental_contracts
        left join addresses
            on raw_rental_contracts.billing_to_address_id = addresses.id
        left join organizations
            on raw_rental_contracts.organization_id = organizations.id
        left join billing_entities
            on raw_rental_contracts.billing_entity_id = billing_entities.id
        left join hofy_subsidiaries
            on raw_rental_contracts.hofy_subsidiary_id = hofy_subsidiaries.id
        left join fx_rates_to_gbp
            on
                raw_rental_contracts.created_date = fx_rates_to_gbp.apply_on
                and raw_rental_contracts.price_currency = fx_rates_to_gbp.from_currency
        left join fx_rates_to_usd
            on
                raw_rental_contracts.created_date = fx_rates_to_usd.apply_on
                and raw_rental_contracts.price_currency = fx_rates_to_usd.from_currency
        left join fx_rates_to_eur
            on
                raw_rental_contracts.created_date = fx_rates_to_eur.apply_on
                and raw_rental_contracts.price_currency = fx_rates_to_eur.from_currency

),

final as (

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

    from rental_contracts
)

select * from final
