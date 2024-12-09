-- stg_deel_payments__product_category

{{
  config(
    materialized = 'view',
    schema = 'deel_payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs

        -- Strings
        contract_type,
        product_category

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data
    from {{ ref('product_category') }}
)

select *
from final
