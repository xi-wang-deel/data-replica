-- int_deel_it_fx_spine

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with date_spine as (

    select
        date_day,
        date_day_month_end
    from {{ ref('int_deel_it_calender') }}

),

fx_rates as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate,
        rate_type,
        dateadd(
            'day',
            -1,
            dateadd(
                'month',
                1,
                date_trunc('month', apply_on)
            )
        ) as apply_on_month_end
    from {{ ref('stg_deel_it_public__exchange_rates') }}

),

-- create entries for currency = same currency gives rate = 1
unique_currencies as (

    select
        from_currency as currency_left,
        from_currency as currency_right
    from fx_rates
    union distinct
    select
        to_currency as currency_left,
        to_currency as currency_right
    from fx_rates

),

fx_pairs as (

    select
        from_currency,
        to_currency
    from fx_rates
    union distinct
    select
        currency_left as from_currency,
        currency_right as to_currency
    from unique_currencies

),

date_fx_spine as (

    select
        date_spine.date_day,
        date_spine.date_day_month_end,
        fx_pairs.from_currency,
        fx_pairs.to_currency
    from date_spine
        cross join fx_pairs

),

fx_month_end_live as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate
    from fx_rates
    where
        apply_on = apply_on_month_end
        and rate_type = 'live'

),

fx_month_end_store as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate
    from fx_rates
    where
        apply_on = apply_on_month_end
        and rate_type = 'store'

),

known_spine_fx_rates as (

    select
        date_fx_spine.date_day as apply_on,
        date_fx_spine.from_currency,
        date_fx_spine.to_currency,
        (
            case
                when date_fx_spine.from_currency = date_fx_spine.to_currency
                    then 1.0
                else
                    coalesce(
                        fx_daily.rate,
                        fx_month_end_live.rate,
                        fx_month_end_store.rate
                    )
            end
        ) as rate
    from date_fx_spine
        left join
            fx_rates as fx_daily
            on
                date_fx_spine.date_day = fx_daily.apply_on
                and date_fx_spine.from_currency = fx_daily.from_currency
                and date_fx_spine.to_currency = fx_daily.to_currency
                and fx_daily.rate_type = 'live'
        left join
            fx_month_end_live
            on
                date_fx_spine.date_day_month_end = fx_month_end_live.apply_on
                and date_fx_spine.from_currency = fx_month_end_live.from_currency
                and date_fx_spine.to_currency = fx_month_end_live.to_currency
        left join
            fx_month_end_store
            on
                date_fx_spine.date_day_month_end = fx_month_end_store.apply_on
                and date_fx_spine.from_currency = fx_month_end_store.from_currency
                and date_fx_spine.to_currency = fx_month_end_store.to_currency

),

windowed_spine_fx_rates as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate,
        last_value(rate ignore nulls) over (
            partition by from_currency, to_currency
            order by apply_on asc
            rows between unbounded preceding and current row
        ) as prior_non_null_value,
        first_value(rate ignore nulls) over (
            partition by from_currency, to_currency
            order by apply_on asc
            rows between current row and unbounded following
        ) as following_non_null_value
    from known_spine_fx_rates

),

final as (

    select
        windowed_spine_fx_rates.apply_on,
        windowed_spine_fx_rates.from_currency,
        windowed_spine_fx_rates.to_currency,
        coalesce(
            windowed_spine_fx_rates.rate,
            windowed_spine_fx_rates.prior_non_null_value,
            windowed_spine_fx_rates.following_non_null_value
        ) as rate,
        concat(windowed_spine_fx_rates.apply_on, '_', windowed_spine_fx_rates.from_currency, '_', windowed_spine_fx_rates.to_currency) as fx_rate_key
    from windowed_spine_fx_rates

)

select *
from final
