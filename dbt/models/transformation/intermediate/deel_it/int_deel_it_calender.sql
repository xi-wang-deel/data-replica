-- int_deel_it_calender

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with date_spine as (

    select date as date_day
    from {{ ref('int_date') }}
    where date_day between '2021-01-01' and '2028-01-01'

),

are_working_days as (

    select
        date_day,
        case when dayofweek(date_day) not in (0, 6) then 1 else 0 end as is_week_day
    from date_spine

),

hofy_periods as (

    select
        date_day,
        date_trunc('week', date_day) as date_week,
        date_trunc('month', date_day) as date_month,
        to_char(date_trunc('month', date_day), 'YYYY Mon') as hofy_month_name,
        last_day(date_day) as date_day_month_end,
        dayofweek(date_day) = 1 as is_monday,
        day(date_day) as day_of_month,
        day(last_day(date_day)) as days_in_current_month,
        day(last_day(dateadd('month', -1, date_day))) as days_in_prior_month,
        date_day = dateadd('day', -1, current_date()) as is_yesterday,
        coalesce(date_day = last_day(date_day), false) as is_last_day_of_month,
        coalesce(date_day = last_day(date_day, 'week'), false) as is_last_day_of_week,
        dateadd(
            'day',
            1,
            date_trunc(
                'week',
                dateadd('day', -1, date_day)
            )
        ) as date_week_starts_monday,
        dateadd(
            'month',
            1,
            date_trunc(
                'quarter',
                dateadd('month', -1, date_day)
            )
        ) as hofy_quarter_start_date,
        dateadd(
            'month',
            1,
            date_trunc(
                'year',
                dateadd('month', -1, date_day)
            )
        ) as hofy_year_start_date,
        concat(
            cast(
                year(dateadd('month', 11, date_day))
                as string
            ),
            'Q',
            cast(
                quarter(dateadd('month', -1, date_day))
                as string
            )
        ) as hofy_quarter_name,
        cast(
            year(dateadd('month', 11, date_day))
            as string
        ) as hofy_year_name
    from date_spine

),

working_day_counter as (

    select
        date_day,
        is_week_day,
        sum(is_week_day) over (
            order by date_day
        ) as idx_week_days
    from are_working_days

),

current_period as (

    select
        hofy_quarter_name,
        hofy_quarter_start_date,
        hofy_year_name
    from hofy_periods
    where date_day = current_date()

),

final as (

    select
        date_spine.date_day,
        hofy_periods.date_week,
        hofy_periods.date_day_month_end,
        hofy_periods.day_of_month,
        hofy_periods.days_in_current_month,
        hofy_periods.days_in_prior_month,
        date_spine.date_day > current_date() as is_future,
        hofy_periods.is_monday,
        hofy_periods.is_yesterday,
        hofy_periods.is_last_day_of_month,
        hofy_periods.is_last_day_of_week,
        hofy_periods.date_week_starts_monday,
        hofy_periods.date_month,
        hofy_periods.hofy_month_name,
        working_day_counter.is_week_day,
        row_number() over (order by date_spine.date_day) as idx_calendar_days,
        working_day_counter.idx_week_days,
        hofy_periods.hofy_quarter_start_date,
        hofy_periods.hofy_year_start_date,
        dateadd(
            'day',
            -1,
            dateadd(
                'month',
                3,
                hofy_periods.hofy_quarter_start_date
            )
        ) as hofy_quarter_end_date,
        hofy_periods.hofy_quarter_name,
        hofy_periods.hofy_year_name,
        hofy_periods.date_month = date_trunc('month', current_date()) as is_current_month,
        coalesce(
            hofy_periods.hofy_quarter_name = current_period.hofy_quarter_name,
            false
        ) as is_current_quarter,
        cast(
            datediff(
                'month',
                hofy_periods.hofy_quarter_start_date,
                current_period.hofy_quarter_start_date
            ) / 3
            as int
        ) as hofy_quarter_reverse_age_sequence,
        coalesce(
            hofy_periods.hofy_year_name = current_period.hofy_year_name,
            false
        ) as is_current_year
    from date_spine
        cross join current_period
        inner join working_day_counter
            on date_spine.date_day = working_day_counter.date_day
        inner join hofy_periods
            on date_spine.date_day = hofy_periods.date_day

)

select *
from final
