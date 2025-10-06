-- ic_forecast_model_input_payout_actual_agg_financial_account

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    enabled = false,
    schema = 'treasury',
    tags = ['hourly']
  )
}}

with load_payout as (
    select
        transaction_id,
        created_at

    from {{ ref('contractor_balances') }}
    where
        created_at >= dateadd(month, -18, current_date())
        and transaction_type = 'pay_out'
),

load_withdrawals as (
    select
        transaction_id,
        case
            when payment_method = 'alviere' and payment_provider_name = 'alviere' then -1 -- We set to financial_account_id -1 to the alviere accounts.
            else tms_financial_account_id
        end as tms_financial_account_id,
        initial_withdrawal_amount_usd

    from {{ ref('contractor_withdrawals_fintech_margin') }}
    where is_deel_card = false
),

load_payout_enriched as (
    select
        po.*,
        wi.*

    from load_payout as po
        left join load_withdrawals as wi on po.transaction_id = wi.transaction_id
),

payout_per_day as (
    select
        tms_financial_account_id as agg_column,
        date_trunc('day', created_at)::date as payout_date,
        sum(initial_withdrawal_amount_usd)::number(10, 2) as sum_one_day_actual_usd

    from load_payout_enriched
    where agg_column is not null
    group by all
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['agg_column', 'payout_date']) }} as unique_key,

        -- Strings
        agg_column,

        -- Numerics
        sum_one_day_actual_usd,

        -- Booleans

        -- Dates
        payout_date

        -- Timestamps

        -- Semi-structured data

    from payout_per_day
)

select *
from final
