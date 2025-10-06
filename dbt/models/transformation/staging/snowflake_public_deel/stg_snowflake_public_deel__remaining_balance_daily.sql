-- stg_snowflake_public_deel__remaining_balance_daily.sql

{{
  config(
    materialized = 'view',
    schema = 'snowflake_public',
    tags = ['bi_daily']
  )
}}

with final as (
    select
        -- IDs
        contract_number,

        -- Strings
        organization_name,
        currency,


        -- Numerics
        free_usage_balance,
        capacity_balance,
        on_demand_consumption_balance,
        rollover_balance,

        -- Booleans

        -- Dates
        date

        -- Timestamp

    from {{ source('snowflake_org_usage', 'remaining_balance_daily') }}
)

select *
from final
