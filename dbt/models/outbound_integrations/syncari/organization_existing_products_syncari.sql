{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'syncari',
    tags = ['daily']
) }}

with final as (
    select
        organization_id,
        account_id,
        product_category_comp,
        product_code,
        is_existing_product,
        interval_month,
        last_paid_date
    from {{ ref('organization_existing_products') }}

)

select * from final
