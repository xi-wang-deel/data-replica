-- rpt_treasury_financial_accounts

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
) }}

with fact_treasury_account_balance_diffs as (
    select
        *,
        datediff(day, balance_at::date, current_date) as days_diff
    from {{ ref('fact_treasury_account_balance_diffs') }}
),

dim_treasury_account as (
    select *
    from {{ ref('dim_treasury_account') }}
),

fact_last_treasury_balance_per_day as (
    select *
    from {{ ref('fact_last_treasury_balance_per_day') }}
),

balances as (-- join balance diff with treasury account/entity/institution
    select
        bd.financial_account_id as financial_account_id,
        le.display_name as display_name,
        ta.account_use,
        ta.name as name,
        ta.opening_date::date as opening_date,
        ta.closing_date::date as closing_date,
        ta.account_status as account_status,
        ta.currency_code as currency_code,
        tfi.provider as provider,
        ta.account_type,
        -- numeric
        extract(day, current_date()) as day_month,
        sum(iff(bd.opening_balance_local_currency is not null, 1, 0)) as count_not_null_opening_balance_local_currency,
        datediff(
            day,
            dateadd(day, -1, iff(opening_date > '2021-01-01', opening_date, '2021-01-01')),
            coalesce(dateadd(day, 1, ta.closing_date::date), current_date())
        ) as date_diff_current_opening_date,
        iff(
            ta.closing_date::date < '2021-01-01',
            0,
            date_diff_current_opening_date - count_not_null_opening_balance_local_currency
        ) as count_of_missing_balances,

        -- balance_diff
        sum(bd.balance_diff) as balance_diff_total,
        sum(iff(bd.balance_at::date < '2024-01-01', bd.balance_diff, 0)) as balance_diff_op_202401,
        {% for year in range(2021, 2026) %}
            sum(iff(date_trunc(year, bd.balance_at) = '{{ year }}-01-01', bd.balance_diff, 0)) as balance_diff_{{ year }},
        {% endfor %}

        {% for year in range(2025, 2028) %}
        {% for q in range(1, 5) %}
        {% set quarter_start = get_quarter_start(year, q) %}
            {% if q < 4 %}
                {% set quarter_end = get_quarter_start(year, q + 1) %}
            {% else %}
            {% set quarter_end = get_quarter_start(year + 1, 1) %}
            {% endif %}
                sum(iff(bd.balance_at >= '{{ quarter_start }}' and bd.balance_at < '{{ quarter_end }}', bd.balance_diff, 0)) as balance_diff_q{{ q }}_{{ year }},
            {% endfor %}
        {% endfor %}


        -- Timestamps
        min(
            iff(
                bd.closing_balance_local_currency is null
                and bd.balance_at < current_date()
                and (bd.balance_at <= ta.closing_date or ta.closing_date is null)
                and bd.balance_at > ta.opening_date,
                bd.balance_at,
                null
            )
        ) as first_missing_balance_at,
        sum(case when ta.closing_date::date < bd.balance_at::date then iff(bd.closing_balance_local_currency is not null, 1, 0) end)
            as balances_after_closing_date,

        /*
        Recent transactions (past 31 days) are more prone to errors, so we aim to increase flexibility in calculating the quality_control_flag.
        The code below checks if summing the balance differences (lc) over intervals between 2 and 31 days results in a sum below 1000 in any period.
        If so, the quality_control_flag is set to positive.
        The data period will vary based on the current date and the last day of the previous month, with a minimum of 10 days.
        Example:
        •	8th September: 10 days
        •	17th September: 17 days
        •	23rd September: 23 days.
         */
        {% for day in range(2, 32) %}
            sum(case when bd.days_diff > {{ day }} then bd.balance_diff end) as balance_diff_totald_{{ day }},
        {% endfor %}
        iff(
            least_ignore_nulls(
                {% for day in range(2, 11) %}
                    abs(balance_diff_totald_{{ day }}),
                {% endfor %}

                -- if the balance_diff day is higher than the current date, it will return null
                {% for day in range(11, 32) %}
                    abs(balance_diff_totald_{{ day }} * iff({{ day }} <= day_month, 1, null)),
                {% endfor %}

                -- if all balance_diff_totald are null, it will return 0 (quality_control_flag = positive)
                -- if they are not null, it will check if the balance diff is higher than 1000
                iff(
                    balance_diff_totald_2 is null
                    {% for day in range(3, 32) %}
                        and balance_diff_totald_{{ day }} is null
                    {% endfor %}
                    ,
                    0,
                    1000
                )
            ) < 1000,
            true,
            false
        ) as diffs_31_days_less_than_1000

    from
        fact_treasury_account_balance_diffs as bd
        left join dim_treasury_account as ta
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
        left join dim_treasury_account as financial_account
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
        fact_treasury_account_balance_diffs as bd
        left join dim_treasury_account as ta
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

    from fact_last_treasury_balance_per_day as last_balance
        left join dim_treasury_account as ta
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
    from dim_treasury_account as ta
        left join fact_last_treasury_balance_per_day as last_balance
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
        round(b.balance_diff_2025, 2) as balance_diff_2025,
        round(b.balance_diff_op_202401, 2) as balance_diff_op_202401,
        round(b.balance_diff_q1_2025, 2) as balance_diff_q1_2025,
        round(b.balance_diff_q2_2025, 2) as balance_diff_q2_2025,
        round(b.balance_diff_q3_2025, 2) as balance_diff_q3_2025,
        round(b.balance_diff_q4_2025, 2) as balance_diff_q4_2025,
        b.balances_after_closing_date,
        b.diffs_31_days_less_than_1000,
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
        or b.diffs_31_days_less_than_1000 = true
        or b.diffs_31_days_less_than_1000 is null as has_balance_diff_less_than_1000,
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
        case
            when b.financial_account_id in (1302, 3107, 8140, 2285) then false --nium / cards
            when b.account_type = 'Subledger' and b.financial_account_id not in (9537) then false --subleger accounts, excluding master account that is deel's
            else true
        end as is_deel_scope,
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
    balance_diff_2025,
    balance_diff_op_202401,
    balance_diff_q1_2025,
    balance_diff_q2_2025,
    balance_diff_q3_2025,
    balance_diff_q4_2025,
    balances_after_closing_date,
    treasury_transactions_before_opening_date,
    treasury_transactions_after_closing,
    count_transactions,
    total_balances_before_opening_date,
    percentage_locked_months,

    -- Booleans
    quality_control_flag,
    is_finance_analytics_tracked,
    is_deel_scope,
    -- Dates
    opening_date,
    closing_date,
    first_missing_balance_at,
    min_unlocked_month,
    start_balance_diff_at


-- Timestamps

-- Semi-structured data

from final
