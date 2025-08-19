-- ic_forecast_model_input_payout_actual_agg

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'treasury',
    tags = ['hourly']
  )
}}

{% set agg_description_list = [
    {'agg_column': 'financial_account_id', 'agg_type': 'financial_account'},
    {'agg_column': 'custom_payment_method_and_currency', 'agg_type': 'payment_method_and_currency'},
    {'agg_column': 'payout_currency', 'agg_type': 'payout_currency'}
] %}

with load_payout as (
    select
        transaction_id,
        transaction_currency as payin_currency,
        created_at

    from {{ ref('contractor_balances') }}
    where
        created_at >= dateadd(month, -18, current_date())
        and transaction_type = 'pay_out'
),

load_payin as (
    select
        transaction_id,
        transaction_currency,
        created_at,
        amount_usd

    from {{ ref('contractor_balances') }}
    where
        created_at >= dateadd(month, -18, current_date())
        and transaction_type = 'pay_out'
),

load_withdrawals as (
    select
        transaction_id,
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
        cashout_currency as payout_currency,
        case
            when payment_method = 'alviere' and payment_provider_name = 'alviere' then -1 -- We set to financial_account_id -1 to the alviere accounts.
            when payment_method = 'coinbase' and payment_provider_name = 'coinbase' then 9 -- We set to the exchange account (financial account id 9) all the payouts from coinbase
            else tms_financial_account_id
        end as financial_account_id,
        initial_withdrawal_amount_usd

    from {{ ref('contractor_withdrawals_fintech_margin') }}
),

load_payout_enriched as (
    select
        po.*,
        wi.*

    from load_payout as po
        left join load_withdrawals as wi on po.transaction_id = wi.transaction_id
),

payin_currency_payin_per_day as (
    select
        'payin_currency' as agg_column,
        'payin_currency' as agg_type,
        date_trunc('day', created_at)::date as payout_date,
        sum(amount_usd)::number(15, 2) as sum_one_day_actual_usd

    from load_payin
    where agg_column is not null
    group by all
),

{% for agg_description in agg_description_list %}
    {{ agg_description.agg_type }}_payout_per_day as (
        select
            {{ agg_description.agg_column }}::text as agg_column,
            '{{ agg_description.agg_type }}' as agg_type,
            date_trunc('day', created_at)::date as payout_date,
            sum(initial_withdrawal_amount_usd)::number(15, 2) as sum_one_day_actual_usd

        from load_payout_enriched
        where agg_column is not null
        group by all
    ),
{% endfor %}

unioned as (
    {% for agg_description in agg_description_list %}
        select *
        from {{ agg_description.agg_type }}_payout_per_day
        {% if not loop.last %}
            union all
        {% endif %}
    {% endfor %}
    union all
    select *
    from payin_currency_payin_per_day
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['agg_column', 'agg_type', 'payout_date']) }} as unique_key,

        -- Strings
        agg_column,
        agg_type,

        -- Numerics
        sum_one_day_actual_usd,

        -- Booleans

        -- Dates
        payout_date

        -- Timestamps

        -- Semi-structured data

    from unioned
)

select *
from final
