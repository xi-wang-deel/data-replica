-- fact_interest_rates.sql

{{
  config(
    materialized = 'view',
    unique_key = 'interest_rate_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        interest_rate_id,
        provider,

        -- Strings
        currency,

        -- Numerics
        credit_base_rate,
        debit_base_rate,

        -- Booleans

        -- Dates

        -- Timestamps
        date,
        created_at,
        _fivetran_synced,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ ref('stg_deel_treasury__interest_rates') }}
)

select *
from final
