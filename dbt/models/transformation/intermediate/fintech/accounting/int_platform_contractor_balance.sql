-- int_platform_contractor_balance
{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with date_spine as (
    select date
    from {{ ref('int_date') }}
    where date <= current_date()
),

-- these next few CTEs calculate contractor balance daily using platform date
-- since the contractor balance daily model uses a different date

contractor_payins as (
    select
        profile_id,
        platform_date,
        amount_usd
    from {{ ref('int_netsuite_reconciliation_contractor_payins') }}
),

contractor_withdrawals as (
    select
        profile_id,
        platform_date,
        amount_usd
    from {{ ref('int_netsuite_reconciliation_contractor_withdrawals') }}
),

payins_and_withdrawals as (
    select *
    from contractor_payins
    union all
    select *
    from contractor_withdrawals
),

profile_dates as (
    select
        profile_id,
        min(platform_date) as min_platform_date,
        max(platform_date) as max_platform_date
    from payins_and_withdrawals
    group by all
),

profile_spine as (
    select
        ds.date as balance_date,
        pd.profile_id
    from profile_dates as pd
        left join date_spine as ds
            on pd.min_platform_date <= ds.date
),

-- calculating the running total of payins up to each day
payins_by_profile as (
    select distinct
        profile_id,
        platform_date,
        sum(amount_usd) over (partition by profile_id order by platform_date) as payins_to_date
    from contractor_payins
),

-- calculating the running total of withdrawals up to each day
withdrawals_by_profile as (
    select distinct
        profile_id,
        platform_date,
        sum(amount_usd) over (partition by profile_id order by platform_date) as withdrawals_to_date
    from contractor_withdrawals
),

-- calculating balance at eod, using the acumulated payins and withdrawals
final as (
    select
        {{ dbt_utils.generate_surrogate_key(['ps.profile_id', 'balance_date']) }} as unique_key,
        ps.profile_id as profile_id,
        ps.balance_date,
        last_day(ps.balance_date) = ps.balance_date as is_last_day_month,
        coalesce(p.payins_to_date, lag(p.payins_to_date) ignore nulls over (partition by ps.profile_id order by ps.balance_date))
            as total_payins_to_date,
        coalesce(w.withdrawals_to_date, lag(w.withdrawals_to_date) ignore nulls over (partition by ps.profile_id order by ps.balance_date))
            as total_withdrawals_to_date,
        coalesce(total_payins_to_date, 0) + coalesce(total_withdrawals_to_date, 0) as balance_eod_usd
    from profile_spine as ps
        left join payins_by_profile as p
            on ps.profile_id = p.profile_id and ps.balance_date = p.platform_date
        left join withdrawals_by_profile as w
            on ps.profile_id = w.profile_id and ps.balance_date = w.platform_date
)

select *
from final
