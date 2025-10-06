-- fx_forecast_ic_payment

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
  )
}}

with date_spine as (
    select date
    from {{ ref('dim_date') }}
    where date between '2023-01-01' and dateadd('month', 6, current_date)
),

currency_spine as (
    select distinct currency_code
    from {{ ref('countries') }}
),

spine as (
    select
        c.*,
        d.*

    from date_spine as d
        left join currency_spine as c
),

ic_payout_load as (
    select *

    from {{ ref('ic_forecast_model_output_daily_payout') }}
    where agg_type = 'payout_currency'
),

ic_payin_load as (
    select *
    from {{ ref('ic_forecast_model_output_daily_payin') }}
    where agg_type = 'payin_currency'
),

load_fx as (
    select
        conversion_date,
        to_currency,
        fx_rate

    from {{ ref('int_forex') }}
    where conversion_date >= '2023-01-01'
),

-- Forecast computation
ic_payin_base_forecast as (
    select
        count_if(is_eom_peak_heuristic)
            over (partition by agg_column, payment_cycle_scale, contract_type, batch_forecast_start_date)
            as count_nb_days_heuristic,
        lag(is_eom_peak_heuristic)
            over (partition by agg_type, agg_column, payment_cycle_scale, contract_type order by forecast_date)
            as previous_day_is_eom_peak_heuristic,
        lead(is_eom_peak_heuristic)
            over (partition by agg_type, agg_column, payment_cycle_scale, contract_type order by forecast_date)
            as next_day_is_eom_peak_heuristic,
        *

    from ic_payin_load
    where forecast_type != 'end_of_month_payday_peak'
),

ic_payin_peak_forecast as (
    select
        0.85 as peak_correction_ratio, -- This correction ratio is aligned with the logic used within the IC Forecast.
        *

    from ic_payin_load
    where forecast_type = 'end_of_month_payday_peak'
),

ic_payin_base_with_peaks_forecast as (
    select
        b.agg_column,
        b.forecast_date,
        b.forecast_usd as base_forecast_usd,
        case
            when b.is_eom_peak_heuristic = false then null
            when b.previous_day_is_eom_peak_heuristic = false then (p.forecast_usd / b.count_nb_days_heuristic) * (1 - p.peak_correction_ratio)
            when b.next_day_is_eom_peak_heuristic = false then (p.forecast_usd / b.count_nb_days_heuristic) * (1 + p.peak_correction_ratio)
            else (p.forecast_usd / b.count_nb_days_heuristic)
        end as peak_forecast_usd,
        iff(b.is_eom_peak_heuristic = false, b.forecast_usd, coalesce(peak_forecast_usd, 0)) as base_forecast_with_peak_forecast_usd

    from ic_payin_base_forecast as b
        left join
            ic_payin_peak_forecast as p
            on
                b.agg_type = p.agg_type
                and b.agg_column = p.agg_column
                and b.payment_cycle_scale = p.payment_cycle_scale
                and b.contract_type = p.contract_type
                and b.batch_forecast_start_date = p.batch_forecast_start_date
),

contractor_balances_with_closest_due_date as (
    select
        datediff('days', pc.due_at, cb.created_at) as diff_due_to_created,
        cb.created_at,
        cb.transaction_currency,
        cb.amount_usd

    from {{ ref('int_contractor_balances') }} as cb
    left join {{ ref('stg_deel_public__payment_cycle') }} as pc on cb.contract_id=pc.contract_id
    where cb.transaction_type = 'pay_in'
        and cb.created_at between dateadd('month', -6, current_date) and date_trunc('month', current_date)
    qualify row_number() over (partition by cb.contract_id order by abs(diff_due_to_created)) = 1
),

ic_payin_due_to_paid_density_function as (
    select distinct
        diff_due_to_created, -- Average days between due date and paid date
        transaction_currency,
        sum(amount_usd) over (partition by transaction_currency, diff_due_to_created) as sum_bucket,
        sum(amount_usd) over (partition by transaction_currency) as sum_total,
        sum_bucket / sum_total as percentage_bucket

    from contractor_balances_with_closest_due_date
    where diff_due_to_created between -5 and 5
),

ic_payout_forecast as (
    select
        f.agg_column as currency,
        f.forecast_date,
        sum(f.one_day_forecast_usd / coalesce(fx_salary_date.fx_rate, fx_today_date.fx_rate)) as forecast_amount_lc,
        sum(f.one_day_forecast_usd) as forecast_amount_usd

    from ic_payout_load as f
        left join load_fx as fx_salary_date on f.agg_column = fx_salary_date.to_currency and f.forecast_date = fx_salary_date.conversion_date
        left join load_fx as fx_today_date on f.agg_column = fx_today_date.to_currency and current_date = fx_today_date.conversion_date
    group by all
),

ic_payin_forecast as (
    select
        f.agg_column as currency,
        f.forecast_date,
        sum((f.base_forecast_with_peak_forecast_usd * pdf.percentage_bucket) / coalesce(fx_salary_date.fx_rate, fx_today_date.fx_rate)) as forecast_amount_lc,
        sum(f.base_forecast_with_peak_forecast_usd * pdf.percentage_bucket) as forecast_amount_usd

    from ic_payin_base_with_peaks_forecast as f
        left join load_fx as fx_salary_date on f.agg_column = fx_salary_date.to_currency and f.forecast_date = fx_salary_date.conversion_date
        left join load_fx as fx_today_date on f.agg_column = fx_today_date.to_currency and current_date = fx_today_date.conversion_date
        left join ic_payin_due_to_paid_density_function as pdf on f.agg_column = pdf.transaction_currency
    group by all
),

-- Actual computation
ic_payout_actual as (
    select
        date_trunc('day', withdrawal_paid_at::date) as actual_date,
        cashout_currency as currency,
        sum(total_cashout_lc) as total_actual_lc,
        sum(total_cashout_usd) as total_actual_usd

    from {{ ref('int_contractor_withdrawals_fintech_margin') }}
    where payment_method != 'alviere' -- we get rid of alviere transaction as cash is not managed by deel
    group by all
),

ic_payin_actual as (
    select
        date_trunc('day', paid_at::date) as actual_date,
        transaction_currency as currency,
        sum(amount_local_currency) as total_actual_lc,
        sum(amount_usd) as total_actual_usd

    from {{ ref('int_contractor_balances') }}
    where transaction_type = 'pay_in'
        and is_subledger_transaction = false -- we get rid of alviere transaction as cash is not managed by deel
    group by all
),

-- Join spine with forecast and actual
ic_payout as (
    select
        'ic_payout' as forecast_type,
        'OUTGOING' as direction,
        s.currency_code as currency,
        s.date as forecast_date,
        sum(coalesce(f.forecast_amount_lc, 0)) as forecast_amount_lc,
        sum(coalesce(f.forecast_amount_usd, 0)) as forecast_amount_usd,
        sum(coalesce(a.total_actual_lc, 0)) as fact_amount_lc,
        sum(coalesce(a.total_actual_usd, 0)) as fact_amount_usd

    from spine as s
        left join ic_payout_forecast as f on s.date = f.forecast_date and s.currency_code = f.currency
        left join ic_payout_actual as a on s.date = a.actual_date and s.currency_code = a.currency
    group by all
),

ic_payin as (
    select
        'ic_payin' as forecast_type,
        'INCOMING' as direction,
        s.currency_code as currency,
        s.date as forecast_date,
        sum(coalesce(f.forecast_amount_lc, 0)) as forecast_amount_lc,
        sum(coalesce(f.forecast_amount_usd, 0)) as forecast_amount_usd,
        sum(coalesce(a.total_actual_lc, 0)) as fact_amount_lc,
        sum(coalesce(a.total_actual_usd, 0)) as fact_amount_usd

    from spine as s
        left join ic_payin_forecast as f on s.date = f.forecast_date and s.currency_code = f.currency
        left join ic_payin_actual as a on s.date = a.actual_date and s.currency_code = a.currency
    group by all
),

unioned as (
    select *
    from ic_payout
    union all
    select *
    from ic_payin
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['forecast_type', 'direction', 'currency', 'forecast_date']) }} as unique_key,
        *

    from unioned
)

select * from final
