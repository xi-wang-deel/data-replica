-- ic_forecast_model_input_payin_to_payout_agg_payment_method_and_currency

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
        contract_id,
        transaction_id,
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
        tms_transaction_date

    from {{ ref('contractor_withdrawals_fintech_margin') }}
    where
        tms_transaction_date >= dateadd(month, -18, current_date())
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
        previous_payout_custom_payment_method_and_currency,
        profile_id,
        min(created_at) as created_at,
        sum(amount_usd) as amount_usd
    from {{ ref('ic_forecast_model_input_payin_enriched') }}
    where
        created_at between dateadd(month, -6, date_trunc('month', current_date())) and date_trunc('month', current_date())
    group by all
),

payin_and_payout_with_row_number as (
    select
        pi.previous_payout_custom_payment_method_and_currency,
        pi.created_at as pay_in_date,
        dayofweek(pi.created_at) as pay_in_week_day,
        date_trunc('day', po.tms_transaction_date) as created_date_payout,
        abs(po.amount_usd) as payout_amount_usd,
        datediff('hour', pi.created_at, po.created_payout_at) as diff_hour_payin_to_payout,
        floor(diff_hour_payin_to_payout / 24) as diff_day_payin_to_payout,
        row_number() over (partition by pi.profile_id order by diff_hour_payin_to_payout) as row_number_closest_payout

    from load_payin_enriched as pi
        left join load_payout_enriched as po on pi.profile_id = po.profile_id
    -- 240 = 10 * 24: Used to translate hours (24) in days (10) and then filter only a difference lower than 10 days.
    where diff_hour_payin_to_payout between 0 and 240
    -- For each of the profile_id, we want to take the closest payout comming after a payin
    qualify row_number_closest_payout = 1
),

payin_to_payout_density_function as (
    select distinct
        pay_in_week_day,
        previous_payout_custom_payment_method_and_currency,
        diff_day_payin_to_payout,
        sum(payout_amount_usd)
            over (partition by diff_day_payin_to_payout, previous_payout_custom_payment_method_and_currency, pay_in_week_day)
            as sum_payout_per_day,
        sum(payout_amount_usd) over (partition by previous_payout_custom_payment_method_and_currency, pay_in_week_day) as sum_total_payout,
        sum_payout_per_day / sum_total_payout as pct_payout_per_day

    from payin_and_payout_with_row_number
    where
        previous_payout_custom_payment_method_and_currency is not null
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['previous_payout_custom_payment_method_and_currency', 'pay_in_week_day', 'diff_day_payin_to_payout']) }}
            as unique_key,

        -- Strings
        previous_payout_custom_payment_method_and_currency,

        -- Numerics
        diff_day_payin_to_payout,
        pct_payout_per_day,

        -- Booleans

        -- Dates
        pay_in_week_day

        -- Timestamps

        -- Semi-structured data

    from payin_to_payout_density_function
)

select *
from final
