-- peo_pricing.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'peo',
    unique_key = 'pricing_peo_id',
    tags = ['hourly'],
  )
}}

with final as (

    select
        -- IDs
        pricing_peo_id,
        pricing_id,
        organization_id,

        -- Strings
        tier,
        duration,
        insured_individuals,

        -- Numerics
        fee_discount,
        implementation_fee,
        employee_fee,
        physical_check_processing_fee,

        -- Booleans

        -- Dates
        pricing_peo_efective_date,

        -- Timestamps
        created_at,
        updated_at

    from {{ ref('int_peo_pricing') }}

)

select *
from final
