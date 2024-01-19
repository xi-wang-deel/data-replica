-- contractor_balances_daily.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly']
  )
}}

with

base_balances as (
    select
        profile_id,
        cumulative_sum_amount_usd,
        created_at,
        date_trunc('day', created_at) as created_date,
        is_eod_balance,
        is_deel_internal

    from {{ ref('contractor_balances') }}
    where created_at >= '2022-01-01'
),

base_profiles_min_max as (
    select
        profile_id,
        min(created_at) as min_date,
        max(created_at) as max_date

    from base_balances
    group by all
),

base_profiles as (
    select
        base_profiles.profile_id,
        base_profiles.min_date as min_date,
        iff(base_balances.cumulative_sum_amount_usd = 0, base_profiles.max_date, current_date()) as max_date

    from base_profiles_min_max as base_profiles
        left join base_balances as base_balances
            on
                base_profiles.profile_id = base_balances.profile_id
                and base_profiles.max_date = base_balances.created_at
                and base_balances.is_eod_balance = true
),

base_dates_profiles as (
    select
        dim_date.date,
        base_profiles.profile_id

    from {{ ref('dim_date') }} as dim_date
        left join base_profiles
            on
                dim_date.date >= base_profiles.min_date::date
                and dim_date.date <= base_profiles.max_date::date
    where dim_date.date >= '2022-01-01' and dim_date.date < current_date()
),

balances_eod_fix as (
    select
        dd.date,
        last_day(dd.date) = dd.date as is_last_day_month,
        dd.profile_id,
        base.cumulative_sum_amount_usd as balance_eod_usd,
        base.is_deel_internal,
        lag(balance_eod_usd) ignore nulls over (partition by dd.profile_id order by dd.date asc) as lead_balance_eod_usd,
        coalesce(balance_eod_usd, lead_balance_eod_usd) as balance_eod_usd_fix

    from base_dates_profiles as dd
        left join base_balances as base
            on
                dd.date = base.created_date
                and dd.profile_id = base.profile_id
                and base.is_eod_balance = true
    qualify balance_eod_usd_fix is not null
)


select
    -- IDs
    {{ dbt_utils.generate_surrogate_key(['profile_id' , 'date']) }} as contractor_balances_daily_id,
    profile_id,

    -- Strings

    -- Numerics
    balance_eod_usd_fix as balance_eod_usd,
    is_deel_internal,

    -- Booleans
    is_last_day_month,

    -- Dates
    date as balance_date

    -- Timestamps

from balances_eod_fix
