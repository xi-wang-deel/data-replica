-- liquidity_eom_snapshot_lock

{{
  config(
    materialized = 'view',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        unique_key,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates
        month,
        snapshot_lock_date,

        -- Timestamps
        saved_at

        -- Semi-structured data

    from {{ ref('stg_deel_treasury__liquidity_eom_snapshot_lock') }}
)

select *
from final
