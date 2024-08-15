-- organization_existing_products
-- this table is used by revops to feed into SF and give reps information on which products are exisitng and therefore not cross-sell for each account 
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['daily']
) }}

with final as (
    select
        unique_key,
        organization_id,
        account_id,
        product_category_comp,
        product_code,
        is_existing_product,
        interval_month,
        last_paid_date
    from {{ ref('int_organization_existing_products_monthly') }}
    where interval_month = date_trunc('month', current_date)
)

select * from final
