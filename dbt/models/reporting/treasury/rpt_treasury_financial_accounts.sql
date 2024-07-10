-- rpt_treasury_financial_accounts.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
) }}

with balances as (
    select
        bd.financial_account_id as financial_account_id,
        ta.account_use,
        ta.name as name,
        le.display_name as display_name,
        ta.opening_date::date as opening_date,
        ta.closing_date::date as closing_date,
        sum(iff(bd.opening_balance_local_currency is not null, 1, 0)) as count_not_null_opening_balance_local_currency,
        datediff(
            day,
            dateadd(day, -1, iff(opening_date > '2021-01-01', opening_date, '2021-01-01')),
            coalesce(dateadd(day, 1, ta.closing_date::date), current_date())
        ) as date_diff_current_opening_date,
        iff(ta.closing_date::date < '2021-01-01', 0, date_diff_current_opening_date - count_not_null_opening_balance_local_currency)
            as count_of_missing_balances,
        ta.account_status as account_status,
        ta.currency_code as currency_code,
        tfi.provider as provider,
        sum(bd.balance_diff) as balance_diff_total,
        sum(iff(date_trunc('year', bd.balance_at) = '2021-01-01', bd.balance_diff, 0)) as balance_diff_2021,
        sum(iff(date_trunc('year', bd.balance_at) = '2022-01-01', bd.balance_diff, 0)) as balance_diff_2022,
        sum(iff(date_trunc('year', bd.balance_at) = '2023-01-01', bd.balance_diff, 0)) as balance_diff_2023,
        sum(iff(date_trunc('year', bd.balance_at) = '2024-01-01', bd.balance_diff, 0)) as balance_diff_2024,
        sum(iff(bd.balance_at::date < '2024-01-01', bd.balance_diff, 0)) as balance_diff_op_202401,
        sum(case when datediff(day, bd.balance_at::date, current_date()) > 2 then bd.balance_diff end) as balance_diff_totald_2,
        sum(case when datediff(day, bd.balance_at::date, current_date()) > 3 then bd.balance_diff end) as balance_diff_totald_3,
        sum(case when datediff(day, bd.balance_at::date, current_date()) > 4 then bd.balance_diff end) as balance_diff_totald_4,
        sum(case when datediff(day, bd.balance_at::date, current_date()) > 5 then bd.balance_diff end) as balance_diff_totald_5,
        sum(case when datediff(day, bd.balance_at::date, current_date()) > 6 then bd.balance_diff end) as balance_diff_totald_6,
        sum(case when datediff(day, bd.balance_at::date, current_date()) > 7 then bd.balance_diff end) as balance_diff_totald_7,
        sum(case when datediff(day, bd.balance_at::date, current_date()) > 8 then bd.balance_diff end) as balance_diff_totald_8,
        sum(case when datediff(day, bd.balance_at::date, current_date()) > 9 then bd.balance_diff end) as balance_diff_totald_9,
        sum(case when datediff(day, bd.balance_at::date, current_date()) > 10 then bd.balance_diff end) as balance_diff_totald_10,
        sum(case when datediff(day, bd.balance_at::date, current_date()) > 11 then bd.balance_diff end) as balance_diff_totald_11,
        sum(case when datediff(day, bd.balance_at::date, current_date()) > 12 then bd.balance_diff end) as balance_diff_totald_12,
        sum(case when datediff(day, bd.balance_at::date, current_date()) > 13 then bd.balance_diff end) as balance_diff_totald_13,
        sum(case when datediff(day, bd.balance_at::date, current_date()) > 14 then bd.balance_diff end) as balance_diff_totald_14,
        sum(case when ta.closing_date::date < bd.balance_at::date then iff(bd.closing_balance_local_currency is not null, 1, 0) end)
            as balances_after_closing_date,
        iff(
            least_ignore_nulls(
                abs(balance_diff_totald_2),
                abs(balance_diff_totald_3),
                abs(balance_diff_totald_4),
                abs(balance_diff_totald_5),
                abs(balance_diff_totald_6),
                abs(balance_diff_totald_7),
                abs(balance_diff_totald_8),
                abs(balance_diff_totald_9),
                abs(balance_diff_totald_10),
                abs(balance_diff_totald_11),
                abs(balance_diff_totald_12),
                abs(balance_diff_totald_13),
                abs(balance_diff_totald_14),
                iff(
                    balance_diff_totald_2 is null
                    and balance_diff_totald_3 is null
                    and balance_diff_totald_4 is null
                    and balance_diff_totald_5 is null
                    and balance_diff_totald_6 is null
                    and balance_diff_totald_7 is null
                    and balance_diff_totald_8 is null
                    and balance_diff_totald_9 is null
                    and balance_diff_totald_10 is null
                    and balance_diff_totald_11 is null
                    and balance_diff_totald_12 is null
                    and balance_diff_totald_13 is null
                    and balance_diff_totald_14 is null,
                    0,
                    1000
                )
            ) < 1000,
            true,
            false
        ) as diffs_14_days_less_than_1000, --this column checks if in the past 14 days the the account had at least 1 balance_diff smaller than 1k
        min(
            iff(
                bd.closing_balance_local_currency is null
                and bd.balance_at < current_date()
                and (bd.balance_at <= ta.closing_date or ta.closing_date is null)
                and bd.balance_at > ta.opening_date,
                bd.balance_at,
                null
            )
        ) as first_missing_balance_at
    from
        {{ ref('fact_treasury_account_balance_diffs') }} as bd
        left join {{ ref('dim_treasury_account') }} as ta
            on bd.financial_account_id = ta.financial_account_id
        left join {{ ref('dim_treasury_deel_entity') }} as le
            on ta.treasury_legal_entity_id = le.treasury_legal_entity_id
        left join {{ ref('dim_treasury_financial_institution') }} as tfi
            on ta.financial_institution_id = tfi.financial_institution_id
    group by all
),

treasury_transactions as (
    select
        financial_account.financial_account_id as financial_account_id,
        financial_account.opening_date::date as opening_date,
        case
            when financial_account.opening_date::date <= '2021-01-01' then true
        end as opening_date_before_2021,
        financial_account.closing_date::date,
        count(
            distinct case
                when all_transactions.created_at::date < financial_account.opening_date::date then all_transactions.financial_transaction_id
            end
        ) as transactions_before_op_date,
        count(
            distinct case
                when all_transactions.created_at::date > financial_account.closing_date::date then all_transactions.financial_transaction_id
            end
        ) as treasury_transactions_after_closing,
        count(all_transactions.financial_transaction_id) as count_transactions,
        iff(opening_date_before_2021 = true, null, transactions_before_op_date) as treasury_transactions_before_opening_date

    from {{ ref('fact_treasury_transactions') }} as all_transactions
        left join {{ ref('dim_treasury_account') }} as financial_account
            on (financial_account.financial_account_id) = (all_transactions.financial_account_id)
    group by all
),

accum_balance as (
    select
        bd.balance_diff,
        bd.balance_at,
        sum(bd.balance_diff) over (partition by bd.financial_account_id order by bd.balance_at) as accum_sum_balance,
        bd.financial_account_id,
        ta.opening_date

    from
        {{ ref('fact_treasury_account_balance_diffs') }} as bd
        left join {{ ref('dim_treasury_account') }} as ta
            on bd.financial_account_id = ta.financial_account_id
),

accum_balance_least as (
    select
        balance_diff,
        balance_at,
        accum_sum_balance,
        financial_account_id,
        min(accum_sum_balance) over (partition by financial_account_id order by balance_at rows between current row and 7 following) as least_07,
        min(accum_sum_balance) over (partition by financial_account_id order by balance_at rows between current row and 20 following) as least_20,
        iff(opening_date < '2023-01-01', least_20, least_07) as least_
    from accum_balance
),

financial_account_first_balance_diff_higher as (
    select
        financial_account_id,
        min(balance_at) as start_balance_diff_at
    from accum_balance_least
    where least_ > 1
    group by all
),

balances_before_opening_date as (
    select
        last_balance.financial_account_id,
        sum(iff(last_balance.date::date < ta.opening_date::date, 1, 0)) as total_balances_before_opening_date

    from {{ ref('fact_last_treasury_balance_per_day') }} as last_balance
        left join {{ ref('dim_treasury_account') }} as ta
            on last_balance.financial_account_id = ta.financial_account_id
    group by all
),

first_and_last_balances as (
    select distinct
        ta.financial_account_id,
        first_value(last_balance.balance) over (partition by last_balance.financial_account_id order by last_balance.date asc) as first_balance,
        last_value(last_balance.balance) over (partition by last_balance.financial_account_id order by last_balance.date asc) as last_balance,
        case
            when ta.opening_date::date <= '2021-01-01' or first_balance is null then 'not_applicable'
            when first_balance = 0 then 'first_balance_ok'
            else 'first_balance_not_ok'
        end as first_balance_type,
        case
            when ta.closing_date is null or ta.closing_date::date <= '2021-01-01' or last_balance is null then 'not_applicable'
            when last_balance = 0 then 'last_balance_ok'
            else 'last_balance_not_ok'
        end as last_balance_type
    from {{ ref('dim_treasury_account') }} as ta
        left join {{ ref('fact_last_treasury_balance_per_day') }} as last_balance
            on ta.financial_account_id = last_balance.financial_account_id
),

financial_account_locks as (
    select
        financial_account_id,
        sum(iff(is_locked = true, 1, 0)) / count(*) as percentage_locked_months,
        min(iff(is_locked = false, month, null)) as min_unlocked_month
    from {{ ref('financial_account_locks') }}
    group by all
),

final as (
    select
        b.financial_account_id,
        b.name,
        b.display_name,
        b.opening_date,
        b.closing_date,
        b.count_not_null_opening_balance_local_currency,
        b.date_diff_current_opening_date,
        b.count_of_missing_balances,
        b.account_status,
        b.currency_code,
        b.provider,
        round(b.balance_diff_total, 2) as balance_diff_total,
        round(b.balance_diff_2021, 2) as balance_diff_2021,
        round(b.balance_diff_2022, 2) as balance_diff_2022,
        round(b.balance_diff_2023, 2) as balance_diff_2023,
        round(b.balance_diff_2024, 2) as balance_diff_2024,
        round(b.balance_diff_op_202401, 2) as balance_diff_op_202401,
        b.balances_after_closing_date,
        b.diffs_14_days_less_than_1000,
        b.first_missing_balance_at,
        coalesce(tt.treasury_transactions_before_opening_date, 0) as treasury_transactions_before_opening_date,
        coalesce(tt.treasury_transactions_after_closing, 0) as treasury_transactions_after_closing,
        coalesce(tt.count_transactions, 0) as count_transactions,
        coalesce(bop.total_balances_before_opening_date, 0) - iff(b.opening_date::date < '2021-01-01', 0, 1) as total_balances_before_opening_date,
        fal.percentage_locked_months,
        fal.min_unlocked_month,
        acc.start_balance_diff_at,
        tt.treasury_transactions_before_opening_date = 0
        or tt.treasury_transactions_before_opening_date is null as has_0_transactions_before_opening_date,
        abs(b.count_of_missing_balances) < 3
        or b.count_of_missing_balances is null
        or datediff(days, b.first_missing_balance_at, current_date()) <= 14
            as has_less_than_3_missing_balances,
        abs(b.balance_diff_total) < 1000
        or b.diffs_14_days_less_than_1000 = true
        or b.diffs_14_days_less_than_1000 is null as has_balance_diff_less_than_1000,
        iff(b.account_status = 'Close', b.closing_date is not null, true) as has_closing_date, --- not in final cte
        (b.balances_after_closing_date = 0 or b.balances_after_closing_date is null) as has_0_balances_after_closing_date,
        flb.first_balance_type,
        flb.last_balance_type,

        iff(
            has_0_transactions_before_opening_date
            and has_less_than_3_missing_balances
            and has_balance_diff_less_than_1000
            and has_closing_date
            and has_0_balances_after_closing_date
            and (flb.first_balance_type in ('not_applicable', 'first_balance_ok'))
            and (flb.last_balance_type in ('not_applicable', 'last_balance_ok')),
            true,
            false
        ) as quality_control_flag,
        case
            when b.financial_account_id in (1302, 3107, 8140, 2285) then false --nium accounts
            when b.account_use in ('FBO') then false
            else true
        end as is_finance_analytics_tracked,
        concat(
            iff(has_0_transactions_before_opening_date, '', 'has_0_transactions_before_opening_date; '),
            iff(has_less_than_3_missing_balances, '', 'has_less_than_3_missing_balances; '),
            iff(has_balance_diff_less_than_1000, '', 'has_balance_diff_less_than_1000; '),
            iff(has_closing_date, '', 'has_closing_date; '),
            iff(has_0_balances_after_closing_date, '', 'has_0_balances_after_closing_date; '),
            iff(flb.first_balance_type in ('not_applicable', 'first_balance_ok'), '', 'first_balance; '),
            iff(flb.last_balance_type in ('not_applicable', 'last_balance_ok'), '', 'last_balance; ')
        ) as quality_issues

    from balances as b
        left join treasury_transactions as tt
            on b.financial_account_id = tt.financial_account_id
        left join financial_account_first_balance_diff_higher as acc
            on b.financial_account_id = acc.financial_account_id
        left join balances_before_opening_date as bop
            on b.financial_account_id = bop.financial_account_id
        left join financial_account_locks as fal
            on b.financial_account_id = fal.financial_account_id
        left join first_and_last_balances as flb
            on b.financial_account_id = flb.financial_account_id
)

select
    -- IDs
    financial_account_id,

    -- Strings
    name,
    display_name,
    account_status,
    currency_code,
    provider,
    first_balance_type,
    last_balance_type,
    quality_issues,

    -- Numerics
    count_not_null_opening_balance_local_currency,
    date_diff_current_opening_date,
    count_of_missing_balances,
    balance_diff_total,
    balance_diff_2021,
    balance_diff_2022,
    balance_diff_2023,
    balance_diff_2024,
    balance_diff_op_202401,
    balances_after_closing_date,
    treasury_transactions_before_opening_date,
    treasury_transactions_after_closing,
    count_transactions,
    total_balances_before_opening_date,
    percentage_locked_months,

    -- Booleans
    quality_control_flag,
    is_finance_analytics_tracked,

    -- Dates
    opening_date,
    closing_date,
    first_missing_balance_at,
    min_unlocked_month,
    start_balance_diff_at


-- Timestamps

-- Semi-structured data

from final
