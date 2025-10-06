-- ic_forecast_model_input_daily_payin

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}

with load_payin_agg as (
    select
        created_date,
        agg_type,
        agg_column,
        sum(sum_amount_usd) as sum_payin_usd,
        sum(count_contract_id) as count_payin_contract

    from {{ ref('ic_forecast_model_input_payin_agg') }}
    group by all
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['agg_type', 'agg_column', 'created_date']) }} as unique_key,

        -- Strings
        agg_type,
        agg_column,

        -- Numerics
        sum_payin_usd,
        count_payin_contract,

        -- Booleans

        -- Dates
        created_date

        -- Timestamps

        -- Semi-structured data
    from load_payin_agg
)

select * from final
