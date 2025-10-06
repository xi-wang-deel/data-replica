-- stg_deel_public__pricing_peo.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'pricing_peo_id',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        id as pricing_peo_id,
        pricing_id,

        -- Strings
        tier,
        duration,
        insured_individuals,

        -- Numerics
        fee_discount,

        -- Booleans

        -- Dates
        effective_date as pricing_peo_efective_date,

        -- Timestamps
        created_at,
        updated_at,

        -- Semi structured data
        fees

    from {{ source('deel_public', 'pricing_peo') }}
    where _fivetran_deleted = false
)

select *
from final
