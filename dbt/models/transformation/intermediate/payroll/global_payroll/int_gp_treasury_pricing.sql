-- int_gp_treasury_pricing.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
  )
}}

with treasury_pricing as (
    select
        -- IDs
        pricing_id,
        country_code,
        treasury_fee,
        replace(treasury_fee['key'], '"')::string as treasury_fee_key,
        replace(treasury_fee['type'], '"')::string as treasury_fee_type,
        replace(treasury_fee['price'], '"')::decimal(15, 2) as treasury_fee_price
    from {{ ref('stg_deel_public__pricing_gp') }}
),

flatten_breakpoint_pricing as (
    select
        tp.pricing_id,
        breakpoint.value:lowerBound::int + 1 as breakpoint_lower_bound,
        breakpoint.value:price::decimal(15, 2) as price
    from treasury_pricing as tp,
        lateral flatten(input => tp.treasury_fee:breakpoints) as breakpoint
),

breakpoint_pricing as (
    select
        pricing_id,
        price,
        breakpoint_lower_bound::string as breakpoint_lower_bound,
        lead(breakpoint_lower_bound) over (partition by pricing_id order by breakpoint_lower_bound) as lead_breakpoint_lower_bound,
        case
            when lead_breakpoint_lower_bound is not null then (lead_breakpoint_lower_bound - 1)::string
            else '999999'
        end as breakpoint_upper_bound
    from flatten_breakpoint_pricing
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key([
                                                'tp.pricing_id',
                                                'tp.treasury_fee_type',
                                                'bp.breakpoint_lower_bound',
                                                'tp.country_code'
        ]) }} as unique_key,
        tp.pricing_id,

        -- Strings
        tp.treasury_fee_key,
        tp.treasury_fee_type,
        tp.country_code,

        -- Numerics
        bp.breakpoint_lower_bound,
        bp.breakpoint_upper_bound,
        coalesce(tp.treasury_fee_price, bp.price) as treasury_fee_price

        -- Booleans
        -- Dates
        -- Timestamps

    from treasury_pricing as tp
        left join breakpoint_pricing as bp
            on tp.pricing_id = bp.pricing_id
)

select *
from final
