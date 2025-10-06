-- ic_forecast_model_input_payin_to_payout_agg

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
    {'agg_column': 'previous_payout_financial_account_id', 'agg_type': 'financial_account'},
    {'agg_column': 'previous_payout_custom_payment_method_and_currency', 'agg_type': 'payment_method_and_currency'},
    {'agg_column': 'payin_currency', 'agg_type': 'payin_currency'},
    {'agg_column': 'previous_payout_currency', 'agg_type': 'payout_currency'}
] %}

with load_payout as (
    select
        transaction_id,
        transaction_currency as payin_currency,
        created_at,
        contract_id,
        profile_id,
        transaction_type,
        transaction_currency,
        transaction_subtype,
        amount_usd,
        created_at as created_payout_at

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
        final_withdrawal_currency as payout_currency,
        case
            when payment_method = 'alviere' and payment_provider_name = 'alviere' then -1 -- We set to financial_account_id -1 to the alviere accounts.
            when payment_method = 'coinbase' and payment_provider_name = 'coinbase' then 9 -- We set to the exchange account (financial account id 9) all the payouts from coinbase
            else tms_financial_account_id
        end as financial_account_id,
        tms_transaction_date,
        initial_withdrawal_amount_usd

    from {{ ref('contractor_withdrawals_fintech_margin') }}
    where tms_transaction_date >= dateadd(month, -18, current_date())
),

load_payout_enriched as (
    select
        po.*,
        wi.*

    from load_payout as po
        left join load_withdrawals as wi on po.transaction_id = wi.transaction_id
),

load_payin_enriched as (
    select
        {% for agg_description in agg_description_list %}
            {{ agg_description.agg_column }}::text as {{ agg_description.agg_column }},
        {% endfor %}
        profile_id,
        created_at,
        amount_usd

    from {{ ref('ic_forecast_model_input_payin_enriched') }}
    where
        created_at between dateadd(month, -6, date_trunc('month', current_date())) and date_trunc('month', current_date())
),

{% for agg_description in agg_description_list %}
    {{ agg_description.agg_type }}_payin_grouped as (
        select
            {{ agg_description.agg_column }}::text as agg_column,
            '{{ agg_description.agg_type }}' as agg_type,
            profile_id,
            min(created_at) as created_at,
            sum(amount_usd) as amount_usd

        from load_payin_enriched
        where
            created_at between dateadd(month, -6, date_trunc('month', current_date())) and date_trunc('month', current_date())
        group by all
    ),
{% endfor %}

{% for agg_description in agg_description_list %}
    {{ agg_description.agg_type }}_payin_and_payout_with_row_number as (
        select
            pi.agg_column,
            pi.agg_type,
            pi.created_at as pay_in_date,
            dayofweek(pi.created_at) as pay_in_week_day,
            date_trunc('day', po.tms_transaction_date) as created_date_payout,
            abs(po.amount_usd) as payout_amount_usd,
            datediff('hour', pi.created_at, po.created_payout_at) as diff_hour_payin_to_payout,
            floor(diff_hour_payin_to_payout / 24) as diff_day_payin_to_payout,
            row_number() over (partition by pi.profile_id order by diff_hour_payin_to_payout) as row_number_closest_payout

        from {{ agg_description.agg_type }}_payin_grouped as pi
            left join load_payout_enriched as po on pi.profile_id = po.profile_id
        -- 240 = 10 * 24: Used to translate hours (24) in days (10) and then filter only a difference lower than 10 days.
        where diff_hour_payin_to_payout between 0 and 240
        -- For each of the profile_id, we want to take the closest payout comming after a payin
        qualify row_number_closest_payout = 1
    ),

    {{ agg_description.agg_type }}_payin_to_payout_density_function as (
        select distinct
            pay_in_week_day,
            agg_column,
            agg_type,
            diff_day_payin_to_payout,
            sum(payout_amount_usd)
                over (partition by diff_day_payin_to_payout, agg_column, pay_in_week_day)
                as sum_payout_per_day,
            sum(payout_amount_usd) over (partition by agg_column, pay_in_week_day) as sum_total_payout,
            sum_payout_per_day / sum_total_payout as pct_payout_per_day

        from {{ agg_description.agg_type }}_payin_and_payout_with_row_number
        where
            agg_column is not null
    ),
{% endfor %}

unioned as (
    {% for agg_description in agg_description_list %}
        select *
        from {{ agg_description.agg_type }}_payin_to_payout_density_function
        {% if not loop.last %}
            union all
        {% endif %}
    {% endfor %}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['agg_column', 'agg_type', 'pay_in_week_day', 'diff_day_payin_to_payout']) }} as unique_key,

        -- Strings
        agg_column,
        agg_type,

        -- Numerics
        diff_day_payin_to_payout,
        pct_payout_per_day,

        -- Booleans

        -- Dates
        pay_in_week_day

        -- Timestamps

        -- Semi-structured data

    from unioned
)

select *
from final
