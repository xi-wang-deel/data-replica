-- stg_seeds_business_units_product_code_mapping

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
        is_recurring,
        is_primary_recurring,
        product_category_comp,
        is_product_sor,
        is_product_credit_eligible,
        revenue_stream_id
    from {{ ref('business_units_product_code_mapping') }}
)

select *
from final
