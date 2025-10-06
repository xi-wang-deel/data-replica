-- fact_deel_it_contract_addons.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily'],
) }}

with final as (

    select

        -- ids
        addon_id,
        billing_entity_id,
        contract_id,
        hofy_subsidiary_id,
        id,
        organization_id,
        purchase_contract_id,
        rental_contract_id,

        -- strings
        addon_name,
        addon_type,
        billing_entity_name,
        country_code,
        country_name,
        hofy_subsidiary_name,
        organization_name,
        payment_schema,
        price_currency,
        region,
        status,
        total_contract_current_value_currency,
        total_contract_initial_value_currency,

        -- numerics
        custom_discount,
        custom_discount_value_amount,
        duration,
        initial_duration,
        list_price,
        monthly_price_amount,
        payment_schema_discount,
        total_contract_initial_value_amount as tcv,
        total_contract_current_value_amount,
        total_contract_current_value_gbp,
        total_contract_current_value_usd,
        total_contract_initial_value_amount,
        total_contract_initial_value_gbp,
        total_contract_initial_value_usd,
        total_discount,

        -- booleans
        is_core,
        lower(addon_name) like '%loaner%' as is_loaner_addon,
        is_premium,

        -- dates
        active_on,
        billing_end_date,
        billing_start_date,
        created_date

    from {{ ref('int_deel_it_contract_addons') }}

)

select * from final
