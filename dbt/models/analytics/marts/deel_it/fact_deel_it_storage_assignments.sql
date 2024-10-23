-- fact_deel_it_storage_assignments.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with final as (

    select

        -- ids
        id,
        item_id,
        management_contract_id,
        organization_id,

        -- strings
        activation_fee_currency,
        billing_entity_name,
        collection_country,
        contract_type,
        delivery_country,
        hofy_subsidiary_name,
        management_contract_country,
        organization_name,
        ownership,
        product_brand,
        product_name,
        status,
        storage_monthly_fee_currency,
        warehouse_name,

        -- numerics
        activation_fee_amount,
        activation_fee_gbp,
        storage_assignment_sequence,
        storage_monthly_fee_amount,
        storage_monthly_fee_gbp,

        -- booleans

        -- dates
        at_warehouse_on,
        collection_cancelled_at,
        collection_pending_at,
        collection_with_courier_on,
        delivered_on,
        delivery_pending_at,
        delivery_with_courier_on

    from {{ ref('stg_hofy_s3__storage_assignments') }}

)

select * from final
