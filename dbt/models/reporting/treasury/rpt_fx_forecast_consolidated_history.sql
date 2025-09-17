-- rpt_fx_forecast_consolidated_history.sql

{{
  config(
    materialized = 'incremental',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    transient = false,
    incremental_strategy='append',
    schema = 'treasury',
    tags = ['daily'],
    full_refresh = false,
    post_hook = ['delete from {{this}} where partition_date < dateadd(month, -1, current_date)']
  )
}}

with final as (
    select
        -- IDs
        unique_key,
        -- Strings
        forecast_type,
        forecast_source,
        direction,
        currency,
        -- Numerics
        forecast_amount_lc,
        forecast_amount_usd,
        -- Booleans
        -- Timestamps
        forecast_date,
        -- Dates
        current_date as partition_date
        -- Semi-structured data

    from {{ ref('fx_forecast_consolidated') }}
    where forecast_date between current_date and dateadd('month', 1, current_date)
)

select *
from final

{% if is_incremental() %}
    where partition_date > (select max(partition_date) from {{ this }})
{% endif %}
