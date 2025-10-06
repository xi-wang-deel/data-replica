-- admin_panel_sales_crediting_product_mapping.sql

{{ config(
    materialized = 'view',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'deel_admin_panel',
    tags = ['deel_admin_panel', 'daily']
) }}

select
    domain_product_name,
    primary_product_code,
    product_category_comp,
    is_product_sor,
    is_product_credit_eligible
from {{ ref('stg_seeds_business_units_product_code_mapping') }}
