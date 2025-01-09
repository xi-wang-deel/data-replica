-- ic_forecast_model_input_payin_agg_financial_account

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    unique_key = 'unique_key',
    enabled = false,
    tags = ['hourly']
  )
}}

with load_payin as (
    select
        previous_payout_financial_account_id,
        coalesce(payment_cycle_scale, 'not_available') as payment_cycle_scale,
        coalesce(contract_type_group, 'not_available') as contract_type_group,
        date_trunc('day', created_at)::date as created_date,
        amount_usd,
        contract_id

    from {{ ref('ic_forecast_model_input_payin_enriched') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['previous_payout_financial_account_id', 'payment_cycle_scale', 'contract_type_group', 'created_date']) }}
            as unique_key,

        -- Strings
        payment_cycle_scale,
        contract_type_group,

        -- Numerics
        previous_payout_financial_account_id,
        sum(amount_usd) as sum_amount_usd,
        count(contract_id) as count_contract_id,

        -- Booleans

        -- Dates
        created_date

        -- Timestamps

        -- Semi-structured data

    from load_payin
    where
        previous_payout_financial_account_id is not null
    group by all
)

select *
from final
