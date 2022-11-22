{{ config(
    materialized = "table",
    tags = ["adhoc"]
) }}

with cte_my_date as (
    select dateadd(day, seq4(), '2018-01-01 00:00:00') as my_date
    from table(generator(rowcount=>4748))
),

final as (
    select
        to_date(my_date) as date,
        to_timestamp(my_date) as date_time,
        year(my_date) as year,
        quarter(my_date) as quarter,
        month(my_date) as month,
        monthname(my_date) as month_name,
        weekofyear(my_date) as week_of_year,
        day(my_date) as day,
        dayofweek(my_date) as day_of_week,
        dayofyear(my_date) as day_of_year,
        case
            when my_date = last_day(my_date)
                then true
            when my_date = current_date()
                then true
            else false
        end as is_month_last_day_or_now
    from cte_my_date
    order by 1 asc
)

select *
from final
