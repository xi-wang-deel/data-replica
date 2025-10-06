-- organization_existing_products_syncari

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'syncari',
    tags = ['daily'],
    enabled = false
) }}

with final as (
    select
        unique_key,
        organization_id,
        account_id,
        product_name_id,
        product_category_comp,
        product_code,
        is_existing_product,
        dbt_valid_from as updated_at
    from {{ ref('export_deel_snowflake__organization_existing_products_snapshot') }}
    where dbt_valid_to is null

)

select * from final
