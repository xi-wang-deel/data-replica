-- stg_deel_public__pricing.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id::int as pricing_id,
        fallback_pricing_id::int as fallback_pricing_id,
        creator_id::int as creator_id,


        -- Strings
        description,
        fee_type,
        type,
        product_type,
        name as pricing_plan_name,

        -- Numerics
        fee as pricing_plan_fee,
        minimum_seats,
        salary_fee,
        expires_after,
        trial_expires_after,
        warranty_amount,

        -- Booleans
        standard as is_standard,
        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi structured data

    from {{ source('deel_public', 'pricing') }}
    where _fivetran_deleted = false

)

select *
from final
