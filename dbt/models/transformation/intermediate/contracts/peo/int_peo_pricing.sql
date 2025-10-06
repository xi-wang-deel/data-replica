-- int_peo_pricing.sql

{{
  config(
    materialized = 'table',
    unique_key = 'pricing_peo_id',
    schema = 'contracts',
    tags = ['hourly'],
  )
}}

with final as (
    select

        -- IDs
        pp.pricing_peo_id,
        pp.pricing_id,
        pa.organization_id,

        -- Strings
        pp.tier,
        pp.duration,
        pp.insured_individuals,

        -- Numerics
        pp.fee_discount,
        pp.fees[0]:amount::float as implementation_fee,
        pp.fees[1]:amount::float as employee_fee,
        pp.fees[2]:amount::float as physical_check_processing_fee,

        -- Booleans

        -- Dates
        pp.pricing_peo_efective_date,

        -- Timestamps
        pp.created_at,
        pp.updated_at

    from {{ ref('stg_deel_public__pricing_peo') }} as pp
        left join {{ ref('stg_deel_public__pricing_applied') }} as pa
            on pp.pricing_id = pa.pricing_id

    where pa.product_type = 'PEO'
)

select *
from final
