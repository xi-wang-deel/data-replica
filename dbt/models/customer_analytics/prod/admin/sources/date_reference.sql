-- date_reference.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_admin',
    tags = ['ddd', 'ddd_source'],
    )
}}

with cte_my_date as (
    select dateadd(day, seq4(), '2018-01-01 00:00:00') as my_date
    from table(generator(rowcount => 4748))
),

final as (
    select
        to_date(my_date) as date,
        to_timestamp(my_date) as date_time,
        year(my_date) as year,
        quarter(my_date) as quarter,
        month(my_date) as month,
        monthname(my_date) as month_name,
        dayname(my_date) as day_name,
        weekofyear(my_date) as week_of_year,
        day(my_date) as day,
        dayofweek(my_date) as day_of_week,
        dayofyear(my_date) as day_of_year,
        trunc(to_date(my_date), 'week') as first_day_of_week,
        last_day(my_date, 'week') as last_day_of_week,
        trunc(to_date(my_date), 'month') as first_day_of_month,
        last_day(my_date, 'month') as last_day_of_month,
        trunc(to_date(my_date), 'quarter') as first_day_of_quarter,
        last_day(my_date, 'quarter') as last_day_of_quarter,
        trunc(to_date(my_date), 'year') as first_day_of_year,
        last_day(my_date, 'year') as last_day_of_year,
        coalesce(date_part(dayofweek, my_date) in (0, 6), false) as is_weekend,
        {{ is_last_day_or_now('week') }},
        {{ is_last_day_or_now('month') }},
        {{ is_last_day_or_now('quarter') }},
        {{ is_last_day_or_now('year') }}
    from cte_my_date
)

select *
from final
