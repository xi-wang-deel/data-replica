-- fact_deel_it_catalogue_daily.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with final as (

    select

        -- ids
        unique_key,
        product_id,
        variant_id,
        sku,

        -- strings
        country,
        country_region,
        product_brand,
        product_category,
        product_name,
        product_tier,

        -- booleans 
        is_core_country,

        -- dates
        date_day


    from {{ ref('stg_hofy_s3__catalogue_daily') }}

)

select * from final
