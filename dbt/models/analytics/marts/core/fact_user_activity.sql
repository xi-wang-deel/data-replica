-- fact_user_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly', 'product']
) }}

with date_spine as (
    select
        date_trunc(day, date) as date,
        case
            when date = last_day(date) and date_trunc('month', date) != date_trunc('month', current_date()) then 1
            when date = current_date() then 1
            else 0
        end as is_month_last_day_or_now
    from {{ ref('dim_date') }}
    where date <= current_date()
),

user_metrics_by_day as (
    select
        user_id,
        is_blocked,
        min(date_trunc(day, dbt_valid_from)) as start_date,
        max(date_trunc(day, coalesce(dbt_valid_to, current_date()))) as end_date
    from {{ ref('user_snapshot') }}
    group by 1, 2
),

final as (
    select
        d.date as reporting_date,
        d.is_month_last_day_or_now,
        count(distinct u.user_id) as count_users,
        count(case when u.is_blocked = true then 1 end) as count_blocked_users
    from
        date_spine as d
        left join user_metrics_by_day as u
            on d.date between u.start_date and u.end_date
    group by 1, 2
)

select *
from final
