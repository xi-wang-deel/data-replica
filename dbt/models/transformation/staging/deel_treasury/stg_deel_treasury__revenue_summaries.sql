-- stg_deel_treasury__revenue_summaries

{{
  config(
    materialized = 'view',
    schema = 'deel_treasury',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        id as revenue_summary_id,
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

    from {{ source('deel_treasury', 'revenue_summaries') }}
    where _fivetran_deleted = false
)

select *
from final
