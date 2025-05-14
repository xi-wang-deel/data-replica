-- rpt_treasury_liquidity_daily_history.sql

{{
  config(
    materialized = 'incremental',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    transient = false,
    incremental_strategy = 'append',
    schema = 'treasury',
    tags = ['daily'],
    full_refresh = false,
    on_schema_change = 'sync_all_columns',
    post_hook = ['delete from {{this}} where saved_at < dateadd(month, -4, current_date)']
  )
}}

-- each day we want to save the data from the last 3 months, and keep this data for another 3 months
-- so on any given day, we will save the previous 3 months data and add the date this data was added
-- then delete whatever was saved more than 3 months ago

with final as (
    select
        -- IDs
        -- Strings
        unique_key,
        entity_name,

        -- Numerics
        amount_usd,
        amount_with_sign_usd,
        amount_eod_fx_usd,
        amount_eod_fx_with_sign_usd,

        -- Booleans
        is_month_last_day_or_now,
        is_assets,
        is_liabilities,
        is_liquidity_equation,

        -- Dates
        date,
        current_date as saved_at

        -- Timestamps
        -- Semi-structured data

    from {{ ref('rpt_treasury_liquidity_daily_unpivot') }}
    where date between dateadd('month', -6, current_date) and current_date
)

select *
from final

{% if is_incremental() %}
    where saved_at > (select coalesce(max(saved_at), '1900-01-01') from {{ this }})
{% endif %}
