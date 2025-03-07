-- dim_deel_dates
{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'marts',
    tags = ['people'],
    )
}}

with date_spine as (
    -- Generate dates from 2020-01-01 to 2030-12-31 (adjust range as needed)
    select dateadd(day, seq4(), '2018-01-01'::date) as calendar_date
    from table(generator(ROWCOUNT => 4018))
)

select
    -- Primary 
    calendar_date,

    year(calendar_date) as year,
    month(calendar_date) as month_num,
    day(calendar_date) as day_num,
    dayofweek(calendar_date) as day_of_week_num, -- 0=Sun, 6=Sat
    dayofyear(calendar_date) as day_of_year_num,
    weekofyear(calendar_date) as week_of_year_num,
    quarter(calendar_date) as quarter_num,

    -- Date Formatting
    to_varchar(calendar_date, 'YYYY-MM-DD') as date_string,
    to_varchar(calendar_date, 'MM/DD/YYYY') as date_mmddyyyy,

    -- Month
    monthname(calendar_date) as month_name,
    left(monthname(calendar_date), 3) as month_name_abbr,

    -- Day
    dayname(calendar_date) as day_name,
    left(dayname(calendar_date), 3) as day_name_abbr,

    -- Periods
    date_trunc('MONTH', calendar_date) as month_start_date,
    last_day(calendar_date) as month_end_date,
    date_trunc('QUARTER', calendar_date) as quarter_start_date,
    last_day(dateadd('MONTH', 2, date_trunc('QUARTER', calendar_date))) as quarter_end_date,
    date_trunc('YEAR', calendar_date) as year_start_date,
    last_day(dateadd('MONTH', 11, date_trunc('YEAR', calendar_date))) as year_end_date,

    -- Labels
    to_varchar(calendar_date, 'YYYY-MM') as year_month,
    'Q' || quarter(calendar_date) || '-' || year(calendar_date) as year_quarter,
    'FY' || case
        when month(calendar_date) >= 7 then year(calendar_date) + 1
        else year(calendar_date)
    end as fiscal_year, -- Assuming July-June fiscal year

    -- Flags
    case when day(calendar_date) = 1 then 1 else 0 end as is_first_day_of_month,
    case when calendar_date = last_day(calendar_date) then 1 else 0 end as is_last_day_of_month,
    case when dayofweek(calendar_date) in (0, 6) then 1 else 0 end as is_weekend,
    case when dayofweek(calendar_date) not in (0, 6) then 1 else 0 end as is_weekday,

    -- Rolling Periods
    dateadd('DAY', -1, calendar_date) as previous_day,
    dateadd('DAY', 1, calendar_date) as next_day,
    dateadd('MONTH', -1, calendar_date) as previous_month_date,
    dateadd('MONTH', 1, calendar_date) as next_month_date,
    dateadd('YEAR', -1, calendar_date) as previous_year_date,
    dateadd('YEAR', 1, calendar_date) as next_year_date,

    -- Relative Periods
    case
        when calendar_date = current_date() then 'Today'
        when calendar_date = dateadd('DAY', -1, current_date()) then 'Yesterday'
        when calendar_date = dateadd('DAY', 1, current_date()) then 'Tomorrow'
        when calendar_date between dateadd('DAY', -6, current_date()) and current_date() then 'Last 7 Days'
        when calendar_date between dateadd('DAY', -29, current_date()) and current_date() then 'Last 30 Days'
        when calendar_date between dateadd('DAY', -89, current_date()) and current_date() then 'Last 90 Days'
        when calendar_date between date_trunc('MONTH', current_date()) and current_date() then 'MTD'
        when calendar_date between date_trunc('QUARTER', current_date()) and current_date() then 'QTD'
        when calendar_date between date_trunc('YEAR', current_date()) and current_date() then 'YTD'
        when year(calendar_date) = year(current_date()) then 'Current Year'
        when year(calendar_date) = year(current_date()) - 1 then 'Last Year'
        when year(calendar_date) = year(current_date()) + 1 then 'Next Year'
        else 'Other'
    end as relative_period,

    -- Trailing periods
    dateadd('DAY', -30, calendar_date) as trailing_30_day_start,
    dateadd('DAY', -90, calendar_date) as trailing_90_day_start,
    dateadd('DAY', -180, calendar_date) as trailing_180_day_start,
    dateadd('DAY', -365, calendar_date) as trailing_365_day_start

from date_spine
order by calendar_date
