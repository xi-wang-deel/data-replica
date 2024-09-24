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
        tms_financial_account_id

    from {{ ref('contractor_withdrawals_fintech_margin') }}
    where
        tms_transaction_date >= dateadd(month, -18, current_date())
        and is_deel_card = false
),

load_contractor_balances_with_withdrawals_financial_account as (
    select
        cb.contract_id,
        cb.transaction_id,
        cb.profile_id,
        cb.transaction_type,
        cb.transaction_currency,
        cb.transaction_subtype,
        cb.amount_usd,
        cb.cumulative_sum_amount_usd,
        cb.created_at,
        cb.created_month,
        wi.tms_financial_account_id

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
        lag(tms_financial_account_id) ignore nulls over (partition by profile_id order by created_at) as previous_payout_financial_account_id,
        lead(tms_financial_account_id) ignore nulls over (partition by profile_id order by created_at) as next_payout_financial_account_id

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
        c.contract_type,
        c.contract_type_group,
        c.contract_type_main,
        c.payment_cycle_scale,
        c.compensation_scale,
        cp.cycle_end_date,
        cp.paid_work_last_complete_month_amount_usd,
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
