-- fact_treasury_missing_balances.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
) }}

with date_spine as (
    select
        a.financial_account_id as financial_account_id,
        to_timestamp_tz(d.date) as date_spine
    from
        {{ ref('dim_date') }} as d
        cross join {{ ref('int_treasury_account') }} as a
    where
        d.date >= '2021-01-01'
        and d.date <= current_date()
        and a.account_status = 'Active'
        and d.date >= a.opening_date
),

treasury_balances as (
    select
        financial_account_id,
        balance_id,
        creator_type,
        case
            when date_trunc(day, date) = date_trunc(day, created_at) then 'balance_created_on_the_same_day_or_the_day_after'
            when datediff(day, date_trunc(day, date), date_trunc(day, created_at)) = 1 then 'balance_created_on_the_same_day_or_the_day_after'
            when datediff(day, date_trunc(day, date), date_trunc(day, created_at)) < 0 then 'balance_created_before_reference_date'
            when
                datediff(day, date_trunc(day, date), date_trunc(day, created_at)) < 7
                then 'balance_created_after_reference_date_between_2_and_6_days'
            when
                datediff(day, date_trunc(day, date), date_trunc(day, created_at)) >= 7
                then 'balance_created_after_reference_date_after_7_or_more_days'
            else 'check'
        end as balance_creation_status,
        case
            when date_trunc(day, date) = date_trunc(day, created_at) then 'on_time'
            when datediff(day, date_trunc(day, date), date_trunc(day, created_at)) = 1 then 'on_time'
            when datediff(day, date_trunc(day, date), date_trunc(day, created_at)) < 0 then 'on_time'
            when datediff(day, date_trunc(day, date), date_trunc(day, created_at)) < 7 then 'on_time'
            when datediff(day, date_trunc(day, date), date_trunc(day, created_at)) >= 7 then 'late'
            else 'check'
        end as balance_creation_status_agg,
        currency,
        usd_balance,
        date_trunc(day, date) as date,
        dateadd(day, -7, date) as delayed_date_at,
        created_at
    from
        {{ ref('fact_last_treasury_balance_per_day') }} --to be referenced to transformation model
),

treasury_first_creator_type as (
    select
        financial_account_id,
        min(date) as first_system_creator_type_at
    from {{ ref('fact_last_treasury_balance_per_day') }} --to be referenced to transformation model
    where creator_type = 'System'
    group by 1
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['ds.financial_account_id', 'ds.date_spine']) }} as missing_balance_id,
        ds.financial_account_id,
        tb.balance_id,

        -- Strings
        case
            when tb.balance_id is null then 'missing_balance'
            else tb.balance_creation_status
        end as balance_creation_status,
        case
            when tb.balance_id is null then 'missing_balance'
            else tb.balance_creation_status_agg
        end as balance_creation_status_agg,
        tb.currency,
        tb.creator_type,

        -- Numerics
        tb.usd_balance,

        -- Booleans
        coalesce(tb.balance_id is null, false) as has_missing_balance,
        iff(dateadd(day, 7, ds.date_spine) >= treasury_first_creator_type.first_system_creator_type_at, true, false) as has_system_creator_type,

        -- Dates
        treasury_first_creator_type.first_system_creator_type_at,
        ds.date_spine as balance_at,
        tb.created_at as balance_created_at
        -- Timestamps

        -- Semi-structured data

    from
        date_spine as ds
        left join treasury_balances as tb
            on
                ds.date_spine = tb.date
                and ds.financial_account_id = tb.financial_account_id
        left join treasury_first_creator_type
            on ds.financial_account_id = treasury_first_creator_type.financial_account_id
    where
        ds.date_spine <= (select max(date) from treasury_balances)
)

select *
from final
