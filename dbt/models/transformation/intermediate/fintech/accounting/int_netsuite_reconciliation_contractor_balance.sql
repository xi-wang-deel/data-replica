-- int_netsuite_reconciliation_contractor_balance

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}

with contractor_balances_netsuite_rec as (
    select *
    from {{ ref('int_platform_contractor_balance') }}
),

platform_profile_balance_daily as (
    select
        profile_id,
        balance_date as date,
        is_last_day_month,
        sum(balance_eod_usd) as platform_balance_usd

    from contractor_balances_netsuite_rec
    group by all
),

platform_contractor_balance as (
    select
        profile_id,
        paid_at::date as paid_date,
        is_contractor_blocked,
        sum(amount_usd) as platform_daily_transaction_amount_usd

    from {{ ref('int_contractor_balances') }}
    group by all
),

platform_profile_balance_daily_enriched as (
    select
        bd.*,
        cb.is_contractor_blocked,
        cb.platform_daily_transaction_amount_usd

    from platform_profile_balance_daily as bd
        left join platform_contractor_balance as cb
            on bd.profile_id = cb.profile_id and bd.date = cb.paid_date
),

load_netsuite as ( /* ns transactions */
    select
        coalesce(profile_id, -1)::number(38, 0) as profile_id,
        transaction_date,
        usd_amount

    from {{ ref('int_netsuite_transaction_lines') }}
    where
        account_number in ('132001', '132000')
        and reversal_date is null
),

ns_profile_spine as (
    select
        profile_id,
        min(transaction_date) as first_transaction_date,
        max(transaction_date) as last_transaction_date

    from load_netsuite
    group by all
),

date_spine as (
    select
        date,
        iff(is_month_last_day_or_now = 1, true, false) as is_month_last_day_or_now

    from {{ ref('int_date') }}
    where date <= current_date
),

ns_date_profile_spine as (
    select
        p.*,
        d.*
    from ns_profile_spine as p
        left join date_spine as d
            on
                p.first_transaction_date <= d.date
),

ns_balance_by_profile as (
    select distinct
        profile_id,
        transaction_date as date,
        sum(usd_amount) over (partition by profile_id order by transaction_date) as balance_to_date

    from load_netsuite
),

ns_daily_transaction as (
    select
        profile_id as profile_id,
        transaction_date as date,
        sum(usd_amount) as ns_daily_transaction_amount_usd

    from load_netsuite
    group by all
),

ns_balance_daily as (
    select
        p.profile_id as ns_profile_id,
        p.date as ns_date,
        coalesce(b.balance_to_date, lag(b.balance_to_date) ignore nulls over (partition by p.profile_id order by p.date)) as ns_balance_usd,
        dt.ns_daily_transaction_amount_usd

    from ns_date_profile_spine as p
        left join ns_balance_by_profile as b
            on p.profile_id = b.profile_id and p.date = b.date
        left join ns_daily_transaction as dt
            on p.profile_id = dt.profile_id and p.date = dt.date
),

joined_balance as (
    select
        coalesce(b.profile_id, ns.ns_profile_id)::varchar as profile_id,
        coalesce(b.date, ns.ns_date) as balance_date,
        case -- Setting a filter on the date because we can have null profile_id in Netsuite.
            when b.date is not null and ns.ns_date is not null then 'platform_and_netsuite'
            when b.date is not null and ns.ns_date is null then 'platform_only'
            when b.date is null and ns.ns_date is not null then 'netsuite_only'
            else 'other'
        end as source,
        b.platform_balance_usd,
        ns.ns_balance_usd,
        round(b.platform_balance_usd - coalesce(ns.ns_balance_usd, 0), 2) as diff_usd,
        abs(diff_usd) as abs_diff_usd,
        b.platform_daily_transaction_amount_usd,
        ns.ns_daily_transaction_amount_usd,
        coalesce(abs(diff_usd) <= 15, false) as is_amount_consistent,
        b.is_contractor_blocked


    from platform_profile_balance_daily_enriched as b
        full outer join ns_balance_daily as ns
            on
                b.profile_id = ns.ns_profile_id
                and b.date = ns.ns_date
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['b.profile_id', 'b.balance_date']) }} as unique_key,
        b.profile_id,

        -- Strings
        b.source,

        -- Numerics
        b.platform_balance_usd,
        b.ns_balance_usd,
        b.diff_usd,
        b.abs_diff_usd,
        b.platform_daily_transaction_amount_usd,
        b.ns_daily_transaction_amount_usd,

        -- Booleans
        b.is_contractor_blocked,
        b.is_amount_consistent,
        d.is_month_last_day_or_now,

        -- Dates
        b.balance_date

    -- Timestamps

    -- Semi-structured data

    from joined_balance as b
        left join date_spine as d on b.balance_date = d.date
    where
        b.balance_date is not null
        and (
            abs(coalesce(b.platform_balance_usd, 0))
            + abs(coalesce(b.ns_balance_usd, 0))
            + abs(coalesce(b.platform_daily_transaction_amount_usd, 0))
            + abs(coalesce(b.ns_daily_transaction_amount_usd, 0))
        )
        != 0
)

select *
from final
