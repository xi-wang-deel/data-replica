-- stg_seeds_business_units_product_code_mapping.sql

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['daily']
) }}

with final as (
    select
        domain_product_name,
        primary_product_code,
        business_unit,
        product_category_comp,
        is_product_sor,
        is_product_credit_eligible
    from {{ ref('business_units_product_code_mapping') }}
)

select *
from final
