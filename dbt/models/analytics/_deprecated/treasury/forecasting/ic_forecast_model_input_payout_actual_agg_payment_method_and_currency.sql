-- ic_forecast_model_input_payout_actual_agg_payment_method_and_currency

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
        final_withdrawal_currency,
        case
            -- Bank transfer
            when payment_method = 'bank_transfer' then 'BANK_TRANSFER'
            -- Instant Card Transfer
            when payment_method = 'instant_card_transfer' and payment_provider_name = 'paysend' then 'INSTANT_CARD_TRANSFER'
            -- Wallet
            when payment_method = 'pay_pal' and payment_provider_name = 'paypal' then 'WALLET'
            when payment_method = 'payoneer' and payment_provider_name = 'payoneer' then 'WALLET'
            when payment_method = 'pix' and payment_provider_name = 'dlocal' then 'WALLET'
            when payment_method = 'dolarapp' and payment_provider_name = 'dolarapp' then 'WALLET'
            -- Wise
            when payment_method = 'transferwise' and payment_provider_name = 'wise' then 'WISE'
            -- Revolut
            when payment_method = 'revolut' and payment_provider_name = 'revolut' then 'REVOLUT'
            -- Cryptos
            when payment_method = 'binance' and payment_provider_name = 'binance' then 'CRYPTO'
            when payment_method = 'coinbase' and payment_provider_name = 'coinbase' then 'CRYPTO'
            -- Astropay
            when payment_method = 'astropay' and payment_provider_name = 'astropay' then 'ASTROPAY'
            -- Revolut
            when payment_method = 'revolut' and payment_provider_name = 'revolut' then 'REVOLUT'
            -- BVNK
            when payment_method = 'bvnk' and payment_provider_name = 'bvnk' then 'BVNK'
            -- Airwallex
            when payment_method = 'deel_card' and payment_provider_name = 'airwallex' then 'AIRWALLEX'
            -- Nium
            when payment_method = 'deel_card' and payment_provider_name = 'nium' then 'NIUM'
            -- Alviere
            when payment_method = 'alviere' and payment_provider_name = 'alviere' then 'ALVIERE'
            else 'OTHER'
        end as custom_payment_method,
        concat(custom_payment_method, '_', final_withdrawal_currency) as custom_payment_method_and_currency,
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
        custom_payment_method_and_currency as agg_column,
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
