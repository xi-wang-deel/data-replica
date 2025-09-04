-- fact_deel_it_product_hardware_policies.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily']
) }}

with final as (

    select

        -- ids
        hardware_policy_id,
        id,
        organization_id,
        product_id,

        -- strings
        hardware_policy_name,
        organization_name,
        parent_product_category,
        product_brand,
        product_category,
        product_name,
        product_tier,

        -- numerics

        -- booleans
        is_refurbished

        -- dates

    from {{ ref('int_deel_it_product_hardware_policies') }}

)

select * from final
