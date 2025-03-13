-- ic_forecast_model_input_payin_enriched

{{
  config(
    materialized = 'table',
    unique_key = 'transaction_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
  )
}}

with load_contractor_balances as (
    select
        contract_id,
        transaction_id,
        profile_id,
        transaction_type,
        transaction_currency,
        transaction_currency as payin_currency,
        transaction_subtype,
        amount_usd,
        cumulative_sum_amount_usd,
        created_at,
        date_trunc('month', created_at) as created_month

    from {{ ref('contractor_balances') }}
    where
        created_at >= dateadd(month, -18, current_date())
),

load_withdrawals as (
    select
        transaction_id,
        case
            when payment_method = 'alviere' and payment_provider_name = 'alviere' then -1 -- We set to financial account -1 the alviere accounts
            when payment_method = 'coinbase' and payment_provider_name = 'coinbase' then 9 -- We set to the exchange account (financial account id 9) all the payouts from coinbase
            else tms_financial_account_id
        end as financial_account_id,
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
        concat(custom_payment_method, '_', final_withdrawal_currency) as custom_payment_method_and_currency


    from {{ ref('contractor_withdrawals_fintech_margin') }}
),

load_contractor_balances_with_withdrawals_financial_account as (
    select
        cb.contract_id,
        cb.transaction_id,
        cb.profile_id,
        cb.transaction_type,
        cb.transaction_currency,
        cb.payin_currency,
        cb.transaction_subtype,
        cb.amount_usd,
        cb.cumulative_sum_amount_usd,
        cb.created_at,
        cb.created_month,
        wi.financial_account_id,
        wi.custom_payment_method,
        wi.final_withdrawal_currency,
        wi.custom_payment_method_and_currency

    from load_contractor_balances as cb
        left join load_withdrawals as wi on cb.transaction_id = wi.transaction_id
),

load_contracts as (
    select
        contract_id,
        contract_type,
        contract_type_group,
        contract_type_main,
        payment_cycle_scale,
        compensation_scale

    from {{ ref('int_contracts') }}
    where
        contract_type_group in ('fixed', 'payg', 'milestone')
),

balance_suroundings_pay_out as (
    select
        *,
        lag(financial_account_id) ignore nulls over (partition by profile_id order by created_at) as previous_payout_financial_account_id,
        lead(financial_account_id) ignore nulls over (partition by profile_id order by created_at) as next_payout_financial_account_id,
        lag(custom_payment_method_and_currency) ignore nulls
            over (partition by profile_id order by created_at)
            as previous_payout_custom_payment_method_and_currency,
        lead(custom_payment_method_and_currency) ignore nulls
            over (partition by profile_id order by created_at)
            as next_payout_custom_payment_method_and_currency,
        lag(final_withdrawal_currency) ignore nulls over (partition by profile_id order by created_at) as previous_payout_currency,
        lead(final_withdrawal_currency) ignore nulls over (partition by profile_id order by created_at) as next_payout_currency

    from load_contractor_balances_with_withdrawals_financial_account
),

load_contract_payment_aggregates as (
    select
        contract_id as payment_aggregate_contract_id,
        cycle_end_date,
        paid_work_last_complete_month_amount_usd

    from {{ ref('int_contract_payment_aggregates') }}
    where
        cycle_start_date >= dateadd(month, -18, current_date())
        and contract_type_main = 'ic'
),

pay_in_enriched as (
    select
        b.contract_id,
        b.transaction_id,
        b.profile_id,
        b.transaction_type,
        b.transaction_currency,
        b.transaction_subtype,
        b.amount_usd,
        b.cumulative_sum_amount_usd,
        b.created_at,
        b.created_month,
        b.previous_payout_financial_account_id,
        b.next_payout_financial_account_id,
        b.previous_payout_custom_payment_method_and_currency,
        b.next_payout_custom_payment_method_and_currency,
        b.previous_payout_currency,
        b.next_payout_currency,
        b.payin_currency,
        c.contract_type,
        c.contract_type_group,
        c.contract_type_main,
        c.payment_cycle_scale,
        c.compensation_scale,
        cp.cycle_end_date,
        cp.paid_work_last_complete_month_amount_usd::number(10, 2) as paid_work_last_complete_month_amount_usd,
        datediff('h', cp.cycle_end_date, b.created_at) as datediff_payin_cycle_end,
        row_number() over (partition by b.contract_id, b.transaction_id order by datediff_payin_cycle_end) as rn

    from balance_suroundings_pay_out as b
        left join load_contracts as c on b.contract_id = c.contract_id
        left join load_contract_payment_aggregates as cp on b.contract_id = cp.payment_aggregate_contract_id and b.created_at > cp.cycle_end_date
    where
        b.transaction_type = 'pay_in'
    -- For each of the payin, we want to get the closest end of cycle which gives paid work for the last month.
    qualify rn = 1
),

final as (
    select
        -- IDs
        transaction_id,
        contract_id,
        profile_id,

        -- Strings
        transaction_currency,
        transaction_subtype,
        contract_type,
        contract_type_group,
        payment_cycle_scale,
        previous_payout_custom_payment_method_and_currency,
        next_payout_custom_payment_method_and_currency,
        previous_payout_currency,
        next_payout_currency,
        payin_currency,

        -- Numerics
        previous_payout_financial_account_id,
        next_payout_financial_account_id,
        amount_usd,
        paid_work_last_complete_month_amount_usd,

        -- Booleans

        -- Dates
        created_month,

        -- Timestamps
        created_at

    -- Semi-structured data

    from pay_in_enriched
)

select *
from final
