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

with ic_payout as (
    select
        'ic_payout' as forecast_type,
        'OUTGOING' as direction,
        agg_column as currency,
        forecast_date,
        one_day_forecast_usd as forecast_amount_usd,
        one_day_actual_usd as fact_amount_usd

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
    where conversion_date >= '2024-01-01'
),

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
        0.3 as peak_correction_ratio, -- This correction ratio is aligned with the logic used within the IC Forecast.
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
        b.forecast_usd + coalesce(peak_forecast_usd, 0) as base_forecast_with_peak_forecast_usd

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

ic_payin_forecast as (
    select
        'ic_payin' as forecast_type,
        'INCOMING' as direction,
        agg_column as currency,
        forecast_date,
        sum(base_forecast_with_peak_forecast_usd) as total_forecast_usd

    from ic_payin_base_with_peaks_forecast
    group by all
),

ic_payin_actual as (
    select
        created_date,
        agg_column as currency,
        sum(sum_amount_usd) as total_actual_usd

    from {{ ref('ic_forecast_model_input_payin_agg') }} -- TODO: Add to the payin exposed table both payin currency and payout currency.
    where agg_type = 'payin_currency'
    group by all
),

ic_payin as (
    select
        ipf.forecast_type,
        ipf.direction,
        ipf.currency,
        ipf.forecast_date,
        ipf.total_forecast_usd,
        ipa.total_actual_usd

    from ic_payin_forecast as ipf
        left join ic_payin_actual as ipa on ipf.forecast_date = ipa.created_date and ipf.currency = ipa.currency
),

unioned as (
    select *
    from ic_payout
    union all
    select *
    from ic_payin
),

unioned_with_lc as (
    select
        u.forecast_type,
        u.direction,
        u.currency,
        u.forecast_date,
        u.forecast_amount_usd * fx.fx_rate as forecast_amount_lc,
        u.forecast_amount_usd,
        u.fact_amount_usd * fx.fx_rate as fact_amount_lc,
        u.fact_amount_usd

    from unioned as u
        left join load_fx as fx on u.currency = fx.to_currency and u.forecast_date = fx.conversion_date
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['forecast_type', 'direction', 'currency', 'forecast_date']) }} as unique_key,
        *

    from unioned_with_lc
)

select * from final
