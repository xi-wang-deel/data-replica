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

with agg_financial_account as (
    select
        created_date,
        'financial_account' as agg_type,
        previous_payout_financial_account_id::text as agg_column,
        sum(sum_amount_usd) as sum_payin_usd,
        sum(count_contract_id) as count_payin_contract

    from {{ ref('ic_forecast_model_input_payin_agg_financial_account') }}
    group by all
),

agg_payment_method_and_currency as (
    select
        created_date,
        'payment_method_and_currency' as agg_type,
        previous_payout_custom_payment_method_and_currency as agg_column,
        sum(sum_amount_usd) as sum_payin_usd,
        sum(count_contract_id) as count_payin_contract

    from {{ ref('ic_forecast_model_input_payin_agg_payment_method_and_currency') }}
    group by all
),

payin_union as (
    select *
    from agg_payment_method_and_currency
    union all
    select *
    from agg_financial_account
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
    from payin_union
)

select * from final
