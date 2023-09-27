-- deel_pto_employee_status.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_pto',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
    )
}}


with pto_logs as (
    select
        profile_id,
        employee_deel_email,
        pto_date,
        datediff(day, current_date(), pto_date::date) as days_from_today,
        coalesce(days_from_today = 0, false) as is_on_pto_now,
        coalesce(days_from_today < 0 and days_from_today >= -2, false) as was_on_pto_in_past_2_days,
        coalesce(days_from_today > 0 and days_from_today <= 5, false) as has_pto_in_next_5_days
    from {{ ref('int_deel_engage_pto_pto_logs') }}
    where datediff(day, pto_date::date, current_date()) between -2 and 5
),

pto_dates as (
    select
        profile_id,
        max(case when pto_date < current_date() then pto_date end) as first_past_pto_date,
        min(case when pto_date > current_date() then pto_date end) as first_future_pto_date
    from {{ ref('int_deel_engage_pto_pto_logs') }}
    group by 1
),

is_on_pto as (
    select
        profile_id,
        employee_deel_email,
        max(is_on_pto_now) as is_on_pto_now
    from pto_logs
    where is_on_pto_now = true
    group by 1, 2
),

was_on_pto_in_past_2_days as (
    select
        profile_id,
        employee_deel_email,
        max(was_on_pto_in_past_2_days) as was_on_pto_in_past_2_days
    from pto_logs
    where was_on_pto_in_past_2_days = true
    group by 1, 2
),

has_pto_in_next_5_days as (
    select
        profile_id,
        employee_deel_email,
        max(has_pto_in_next_5_days) as has_pto_in_next_5_days
    from pto_logs
    where has_pto_in_next_5_days = true
    group by 1, 2
),

final as (
    select distinct
        pl.profile_id,
        pl.employee_deel_email,
        pd.first_past_pto_date,
        pd.first_future_pto_date,
        coalesce(ip.is_on_pto_now, false) as is_on_pto_now,
        coalesce(wp.was_on_pto_in_past_2_days, false) as was_on_pto_in_past_2_days,
        coalesce(hp.has_pto_in_next_5_days, false) as has_pto_in_next_5_days
    from pto_logs as pl
        left join pto_dates as pd
            on pd.profile_id = pl.profile_id
        left join is_on_pto as ip
            on ip.profile_id = pl.profile_id
        left join was_on_pto_in_past_2_days as wp
            on wp.profile_id = pl.profile_id
        left join has_pto_in_next_5_days as hp
            on hp.profile_id = pl.profile_id
)

select *
from final
