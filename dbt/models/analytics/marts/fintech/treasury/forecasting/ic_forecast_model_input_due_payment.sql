-- ic_forecast_model_input_due_payment

{{
  config(
    materialized = 'table',
    unique_key = 'payment_cycle_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
  )
}}

with load_payment_cycle as (
    select
        *,
        date_trunc('day', due_at) as payment_due_date

    from {{ ref('stg_deel_public__payment_cycle') }}
    where start_at >= dateadd(month, -18, current_date())
),

due_payment_with_synthetic_date as (
    select
        pc.due_at,
        pc.start_at,
        date_trunc('day', pc.due_at) as payment_due_date,
        pc.contract_id,
        false as is_due_payment_synthetic,
        pc.payment_cycle_id::string as payment_cycle_id

    from load_payment_cycle as pc
    union all
    select
        due_at,
        sdp.start_at,
        date_trunc('day', sdp.due_at) as payment_due_date,
        sdp.contract_id,
        true as is_due_payment_synthetic,
        sdp.unique_key as payment_cycle_id

    from {{ ref('ic_forecast_model_input_synthetic_due_payment') }} as sdp
    where is_synthetic = true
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

average_monthly_pay_in_financial_account as (
    select
        created_month,
        previous_payout_financial_account_id,
        contract_type_group,
        payment_cycle_scale,
        avg(amount_usd)::number(10, 2) as avg_pay_in_financial_account_amount_usd

    from {{ ref('ic_forecast_model_input_payin_enriched') }}
    where created_at >= dateadd(month, -18, current_date())
    group by all
),

average_monthly_pay_in_payment_method_and_currency as (
    select
        created_month,
        previous_payout_custom_payment_method_and_currency,
        contract_type_group,
        payment_cycle_scale,
        avg(amount_usd)::number(10, 2) as avg_pay_in_payment_method_and_currency_amount_usd

    from {{ ref('ic_forecast_model_input_payin_enriched') }}
    where created_at >= dateadd(month, -18, current_date())
    group by all
),

average_monthly_pay_in_payout_currency as (
    select
        created_month,
        previous_payout_currency,
        contract_type_group,
        payment_cycle_scale,
        avg(amount_usd)::number(10, 2) as avg_pay_in_payout_currency_amount_usd

    from {{ ref('ic_forecast_model_input_payin_enriched') }}
    where created_at >= dateadd(month, -18, current_date())
    group by all
),

average_monthly_pay_in_payin_currency as (
    select
        created_month,
        payin_currency,
        contract_type_group,
        payment_cycle_scale,
        avg(amount_usd)::number(10, 2) as avg_pay_in_payin_currency_amount_usd

    from {{ ref('ic_forecast_model_input_payin_enriched') }}
    where created_at >= dateadd(month, -18, current_date())
    group by all
),

load_pay_in as (
    select
        pi.contract_id,
        pi.profile_id,
        pi.previous_payout_financial_account_id,
        pi.previous_payout_currency,
        pi.payin_currency,
        pi.previous_payout_custom_payment_method_and_currency,
        pi.created_at,
        pi.created_month as payin_created_month,
        ampifa.avg_pay_in_financial_account_amount_usd,
        iff(
            pi.paid_work_last_complete_month_amount_usd != 0,
            pi.paid_work_last_complete_month_amount_usd,
            ampifa.avg_pay_in_financial_account_amount_usd
        )
            as estimated_paid_work_last_month_financial_account_amount_usd,
        ampipmc.avg_pay_in_payment_method_and_currency_amount_usd,
        iff(
            pi.paid_work_last_complete_month_amount_usd != 0,
            pi.paid_work_last_complete_month_amount_usd,
            ampipmc.avg_pay_in_payment_method_and_currency_amount_usd)
            as estimated_paid_work_last_month_payment_method_and_currency_amount_usd,
        ampipoc.avg_pay_in_payout_currency_amount_usd,
        iff(
            pi.paid_work_last_complete_month_amount_usd != 0,
            pi.paid_work_last_complete_month_amount_usd,
            ampipoc.avg_pay_in_payout_currency_amount_usd)
            as estimated_paid_work_last_month_payout_currency_amount_usd,
        ampipic.avg_pay_in_payin_currency_amount_usd,
        iff(
            pi.paid_work_last_complete_month_amount_usd != 0,
            pi.paid_work_last_complete_month_amount_usd,
            ampipic.avg_pay_in_payin_currency_amount_usd)
            as estimated_paid_work_last_month_payin_currency_amount_usd

    from {{ ref('ic_forecast_model_input_payin_enriched') }} as pi
        left join
            average_monthly_pay_in_financial_account as ampifa
            on
                pi.created_month = ampifa.created_month
                and pi.previous_payout_financial_account_id = ampifa.previous_payout_financial_account_id
                and pi.payment_cycle_scale = ampifa.payment_cycle_scale
                and pi.contract_type_group = ampifa.contract_type_group
        left join
            average_monthly_pay_in_payment_method_and_currency as ampipmc
            on
                pi.created_month = ampipmc.created_month
                and pi.previous_payout_custom_payment_method_and_currency = ampipmc.previous_payout_custom_payment_method_and_currency
                and pi.payment_cycle_scale = ampipmc.payment_cycle_scale
                and pi.contract_type_group = ampipmc.contract_type_group
        left join
            average_monthly_pay_in_payout_currency as ampipoc
            on
                pi.created_month = ampipoc.created_month
                and pi.previous_payout_currency = ampipoc.previous_payout_currency
                and pi.payment_cycle_scale = ampipoc.payment_cycle_scale
                and pi.contract_type_group = ampipoc.contract_type_group
        left join
            average_monthly_pay_in_payin_currency as ampipic
            on
                pi.created_month = ampipic.created_month
                and pi.payin_currency = ampipic.payin_currency
                and pi.payment_cycle_scale = ampipic.payment_cycle_scale
                and pi.contract_type_group = ampipic.contract_type_group
    where pi.created_at >= dateadd(month, -18, current_date())
),

due_payment_with_closest_pay_in as (
    select
        dp.due_at,
        dp.start_at,
        dp.payment_due_date,
        dp.is_due_payment_synthetic,
        dp.payment_cycle_id,
        c.contract_id,
        c.contract_type,
        c.contract_type_group,
        c.contract_type_main,
        c.payment_cycle_scale,
        c.compensation_scale,
        pi.profile_id,
        pi.previous_payout_financial_account_id,
        pi.previous_payout_custom_payment_method_and_currency,
        pi.previous_payout_currency,
        pi.payin_currency,
        pi.created_at,
        pi.payin_created_month,
        pi.avg_pay_in_financial_account_amount_usd,
        pi.estimated_paid_work_last_month_financial_account_amount_usd,
        pi.avg_pay_in_payment_method_and_currency_amount_usd,
        pi.estimated_paid_work_last_month_payment_method_and_currency_amount_usd,
        pi.avg_pay_in_payout_currency_amount_usd,
        pi.estimated_paid_work_last_month_payout_currency_amount_usd,
        pi.avg_pay_in_payin_currency_amount_usd,
        pi.estimated_paid_work_last_month_payin_currency_amount_usd,
        abs(datediff('m', dp.due_at, pi.created_at)) as diff_due_date_and_pay_in,
        row_number() over (partition by dp.contract_id, dp.payment_due_date order by diff_due_date_and_pay_in) as row_number_closest_pay_in

    from due_payment_with_synthetic_date as dp
        left join load_contracts as c on dp.contract_id = c.contract_id
        left join load_pay_in as pi on dp.contract_id = pi.contract_id
    -- For each of the due payment, we want to get the closest pay in from it. So that we can get the financial account to linked the due payment to.
    qualify row_number_closest_pay_in = 1
),

final as (
    select
        -- IDs
        payment_cycle_id,
        contract_id,

        -- Strings
        contract_type,
        contract_type_group,
        payment_cycle_scale,
        previous_payout_custom_payment_method_and_currency,
        previous_payout_currency,
        payin_currency,

        -- Numerics
        previous_payout_financial_account_id,
        avg_pay_in_financial_account_amount_usd,
        estimated_paid_work_last_month_financial_account_amount_usd,
        avg_pay_in_payment_method_and_currency_amount_usd,
        estimated_paid_work_last_month_payment_method_and_currency_amount_usd,
        avg_pay_in_payout_currency_amount_usd,
        estimated_paid_work_last_month_payout_currency_amount_usd,
        avg_pay_in_payin_currency_amount_usd,
        estimated_paid_work_last_month_payin_currency_amount_usd,

        -- Booleans
        is_due_payment_synthetic,

        -- Dates
        payment_due_date,
        payin_created_month,

        -- Timestamps
        due_at as payment_due_at,
        created_at as payin_created_at

        -- Semi-structured data

    from due_payment_with_closest_pay_in
)

select *
from final
