-- dim_gp_treasury_pricing.sql

{{ config(
    materialized = 'view',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        unique_key,
        pricing_id,

        -- Strings
        treasury_fee_key,
        treasury_fee_type,


        -- Numerics
        breakpoint_lower_bound,
        breakpoint_upper_bound,
        treasury_fee_price

        -- Booleans
        -- Dates
        -- Timestamps
    from {{ ref('int_gp_treasury_pricing') }}
)

select *
from final
