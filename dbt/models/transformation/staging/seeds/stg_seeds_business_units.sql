-- stg_seeds_business_units.sql

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['daily']
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['business_unit', 'primary_product_code']) }} as unique_key,
        business_unit,
        primary_product_code
    from {{ ref('business_units') }}
)

select *
from final
