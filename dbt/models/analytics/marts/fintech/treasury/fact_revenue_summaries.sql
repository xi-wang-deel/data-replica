-- fact_revenue_summaries.sql

{{
  config(
    materialized = 'view',
    unique_key = 'revenue_summary_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        revenue_summary_id,
        provider,

        -- Strings
        currency,
        account_number,
        account_name,

        -- Numerics
        participant_interest_daily,
        interest_daily,
        benefit_period_to_date,
        participant_interest_period_to_date,
        interest_period_to_date,
        adjusted_balance,
        benefit_daily,
        balance,

        -- Booleans

        -- Dates

        -- Timestamps
        revenue_date,
        created_at,
        _fivetran_synced,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ ref('stg_deel_treasury__revenue_summaries') }}
)

select *
from final
