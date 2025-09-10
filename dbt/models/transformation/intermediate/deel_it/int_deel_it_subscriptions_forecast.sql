-- int_deel_it_subscriptions_forecast
{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}


-- date-spine 
-- used to be a dynamic date selector, but we've changed it to a date spine for modelling purposes
with
months as (
    select
        date_trunc('month', date_day)::date as for_month_start,
        last_day(date_trunc('month', date_day))::date as for_month_end
    from {{ ref('int_deel_it_calender') }}
    where date_day between '2025-01-01' and current_date()
    group by 1, 2
    order by 1
),

-- subscriptions, and how many months the subscription is for 
subscriptions_q as (
    select
        s.*,
        (
            (date_part('year', s.end_date) - date_part('year', s.start_date)) * 12
            + (date_part('month', dateadd(day, 1, s.end_date)) - date_part('month', s.start_date))
        ) as months
    from
        {{ ref('stg_deel_it_public__subscriptions') }} as s
),

-- for each month, is the subscription active, and if so, what is its billing frequency 
subscriptions_for_month as (
    select
        s.*,
        m.for_month_start,
        m.for_month_end
    from subscriptions_q as s
    inner join months as m
        on s.start_date <= m.for_month_end
        and s.end_date >= m.for_month_start
    where
        (
            s.billing_frequency = 'monthly'
            and m.for_month_end between s.start_date and s.end_date
        ) or (
            s.billing_frequency = 'annual'
            and m.for_month_end between s.start_date and s.end_date
            and date_part('month', s.start_date) = date_part('month', m.for_month_end)
        ) or (
            s.billing_frequency = 'upfront'
            and m.for_month_end between s.start_date and s.end_date
            and s.start_date between m.for_month_start and m.for_month_end
        )
),

-- billables for each subscription for each month, calculated under bill amount 
billables as (
    select
        sfm.subscription_id,
        sfm.billing_type,
        sfm.billing_frequency,
        sfm.version,
        sfm.start_date,
        sfm.end_date,
        sfm.for_month_start,
        sfm.for_month_end,
        sfm.unit_price_currency,
        sfm.unit_price_amount,
        sfm.quantity,
        sfm.months,
        case
            when sfm.version = 'v1' and sfm.billing_frequency = 'monthly' then sfm.unit_price_amount * sfm.quantity
            when sfm.version = 'v1' and sfm.billing_frequency = 'annual' and sfm.months is not null and sfm.months < 12
                then sfm.unit_price_amount * sfm.months * sfm.quantity
            when sfm.version = 'v1' and sfm.billing_frequency = 'annual' then sfm.unit_price_amount * 12 * sfm.quantity
            when sfm.version = 'v1' and sfm.billing_frequency = 'upfront' then sfm.unit_price_amount * sfm.months * sfm.quantity
            else sfm.unit_price_amount * sfm.quantity
        end as bill_amount
    from subscriptions_for_month as sfm
),

-- aggregate subscription bills and convert to USD using FX on month-end
billables_usd as (
    select
        b.subscription_id,
        b.billing_type,
        b.billing_frequency,
        b.unit_price_currency,
        b.for_month_start,
        b.for_month_end,
        sum(b.bill_amount) as total_bill_amount,
        -- FX lookup on month-end to USD (use apply_on/from_currency/to_currency pattern)
        fx_to_usd.rate as rate_to_usd
    from billables as b
        left join {{ ref('int_deel_it_fx_spine') }} as fx_to_usd
            on
                b.for_month_end = fx_to_usd.apply_on
                and b.unit_price_currency = fx_to_usd.from_currency
                and fx_to_usd.to_currency = 'USD'
    group by
        b.subscription_id,
        b.billing_type,
        b.billing_frequency,
        b.unit_price_currency,
        b.for_month_start,
        b.for_month_end,
        fx_to_usd.rate
),

-- date spine for the month (one row per calendar day) using calendar
days as (
    -- full day spine from historical start up to current date
    select cal.date_day as day
    from {{ ref('int_deel_it_calender') }} as cal
    where cal.date_day between '2025-01-01' and current_date()
),

-- Query I was given basically gives me what is expected for the whole month. 
-- Essentially, that means I have to distribute the monthly bills evenly across num days in the month and aggregate sum per day (otherwise every day will give me the whole month's revenue)
daily_alloc as (
    select
        date_trunc('month', bu.for_month_start)::date as revenue_month,
        d.day as revenue_date,
        case
            when bu.billing_type = 'mdm' then 'IT Software Resale'
            when bu.billing_type in ('saas', 'it_seat') then 'Deel IT Platform Subscription'
            when bu.billing_type = 'it_service_desk' then 'IT Service Desk'
            else 'Other'
        end as revenue_stream,
        sum(
            (bu.total_bill_amount * coalesce(bu.rate_to_usd, case when bu.unit_price_currency = 'USD' then 1 else 0 end))
            / (datediff('day', bu.for_month_start, bu.for_month_end) + 1)
        )::number(38, 6) as revenue_in_usd
    from billables_usd as bu
        inner join days as d on d.day between bu.for_month_start and bu.for_month_end
    group by 1, 2, 3
)

select
  {{ dbt_utils.generate_surrogate_key([
      'revenue_stream',
      'revenue_date',
      'revenue_in_usd'
    ]) }} as unique_key,
    *
from daily_alloc
order by revenue_month desc, revenue_date desc