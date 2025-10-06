-- sat_date.sql
-- This model generates a date spine for the years 2018 to 2028, including various date attributes and flags.
{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'satellites',
    tags = ['people'],
    )
}}

with date_spine as (
    -- Generate dates from 2018-01-01 to 2028-12-31 (4018 days)
    select dateadd(day, seq4(), '2018-01-01'::date) as calendar_date
    from table(generator(ROWCOUNT => 4018))
)

select
    -- Primary 
    calendar_date,

    -- Basic Date Components
    year(calendar_date) as year,
    month(calendar_date) as month_num,
    day(calendar_date) as day_num,
    dayofweek(calendar_date) as day_of_week_num, -- 0=Sun, 6=Sat
    dayofyear(calendar_date) as day_of_year_num,
    weekofyear(calendar_date) as week_of_year_num,
    quarter(calendar_date) as quarter_num,

    -- ISO Date Components
    to_char(calendar_date, 'IYYY') as iso_year,
    to_char(calendar_date, 'IW') as iso_week,
    to_char(calendar_date, 'IYYY-IW') as iso_year_week,

    -- Date Formatting
    to_varchar(calendar_date, 'YYYY-MM-DD') as date_string,
    to_varchar(calendar_date, 'MM/DD/YYYY') as date_mmddyyyy,

    -- Month
    monthname(calendar_date) as month_name,
    left(monthname(calendar_date), 3) as month_name_abbr,

    -- Day
    dayname(calendar_date) as day_name,
    left(dayname(calendar_date), 3) as day_name_abbr,

    -- Quarter
    lpad(quarter(calendar_date)::string, 2, '0') as quarter_of_year,
    'Q' || quarter(calendar_date) || '-' || year(calendar_date) as year_quarter,

    -- Period Start/End Dates
    date_trunc('MONTH', calendar_date) as month_start_date,
    last_day(calendar_date) as month_end_date,
    date_trunc('QUARTER', calendar_date) as quarter_start_date,
    last_day(dateadd('MONTH', 2, date_trunc('QUARTER', calendar_date))) as quarter_end_date,
    date_trunc('YEAR', calendar_date) as year_start_date,
    last_day(dateadd('MONTH', 11, date_trunc('YEAR', calendar_date))) as year_end_date,

    -- Week start and end dates (assuming weeks start on Sunday = 0)
    dateadd(
        'DAY',
        -dayofweek(calendar_date),
        calendar_date
    ) as week_start_date,

    dateadd(
        'DAY',
        6 - dayofweek(calendar_date),
        calendar_date
    ) as week_end_date,

    -- Labels
    to_varchar(calendar_date, 'YYYY-MM') as year_month,

    -- Day Metrics
    -- Day of quarter (1-based)
    datediff(
        'DAY',
        date_trunc('QUARTER', calendar_date),
        calendar_date
    ) + 1 as day_of_quarter,

    -- Days in quarter
    datediff(
        'DAY',
        date_trunc('QUARTER', calendar_date),
        dateadd('DAY', 1, last_day(dateadd('MONTH', 2, date_trunc('QUARTER', calendar_date))))
    ) as days_in_quarter,

    -- Business Days
    -- Business day of month (counting only weekdays)
    (
        select count(*)
        from date_spine as inner_spine
        where
            inner_spine.calendar_date <= date_spine.calendar_date
            and month(inner_spine.calendar_date) = month(date_spine.calendar_date)
            and year(inner_spine.calendar_date) = year(date_spine.calendar_date)
            and dayofweek(inner_spine.calendar_date) not in (0, 6)
    ) as business_day_of_month,

    -- Count of business days in month
    (
        select count(*)
        from date_spine as inner_spine
        where
            dayofweek(inner_spine.calendar_date) not in (0, 6)
            and inner_spine.calendar_date between date_trunc('MONTH', date_spine.calendar_date)
            and last_day(date_spine.calendar_date)
    ) as business_days_in_month,

    -- Fiscal Calendar (Assuming July-June fiscal year)
    -- Fiscal Year
    'FY' || case
        when month(calendar_date) >= 7 then year(calendar_date) + 1
        else year(calendar_date)
    end as fiscal_year,

    -- Fiscal month
    case
        when month(calendar_date) >= 7 then month(calendar_date) - 6
        else month(calendar_date) + 6
    end as fiscal_month_num,

    -- Fiscal quarter
    case
        when month(calendar_date) between 7 and 9 then 1
        when month(calendar_date) between 10 and 12 then 2
        when month(calendar_date) between 1 and 3 then 3
        when month(calendar_date) between 4 and 6 then 4
    end as fiscal_quarter_num,

    -- Fiscal quarter labels
    'FQ' || case
        when month(calendar_date) between 7 and 9 then '1'
        when month(calendar_date) between 10 and 12 then '2'
        when month(calendar_date) between 1 and 3 then '3'
        when month(calendar_date) between 4 and 6 then '4'
    end || '-' || case
        when month(calendar_date) >= 7 then year(calendar_date) + 1
        else year(calendar_date)
    end as fiscal_quarter_year,

    -- Fiscal year start and end dates
    case
        when month(calendar_date) >= 7
            then date_from_parts(year(calendar_date), 7, 1)
        else date_from_parts(year(calendar_date) - 1, 7, 1)
    end as fiscal_year_start_date,

    case
        when month(calendar_date) >= 7
            then date_from_parts(year(calendar_date) + 1, 6, 30)
        else date_from_parts(year(calendar_date), 6, 30)
    end as fiscal_year_end_date,

    -- Flags
    -- Date Flags
    case when day(calendar_date) = 1 then 1 else 0 end as is_first_day_of_month,
    case when calendar_date = last_day(calendar_date) then 1 else 0 end as is_last_day_of_month,
    case when dayofweek(calendar_date) in (0, 6) then 1 else 0 end as is_weekend,
    case when dayofweek(calendar_date) not in (0, 6) then 1 else 0 end as is_weekday,

    -- Quarter Flags
    case when calendar_date = date_trunc('QUARTER', calendar_date) then 1 else 0 end as is_first_day_of_quarter,
    case when calendar_date = last_day(dateadd('MONTH', 2, date_trunc('QUARTER', calendar_date))) then 1 else 0 end as is_last_day_of_quarter,

    -- Year Flags
    case when calendar_date = date_trunc('YEAR', calendar_date) then 1 else 0 end as is_first_day_of_year,
    case when calendar_date = last_day(dateadd('MONTH', 11, date_trunc('YEAR', calendar_date))) then 1 else 0 end as is_last_day_of_year,

    -- Fiscal Year Flags
    case when month(calendar_date) = 7 and day(calendar_date) = 1 then 1 else 0 end as is_first_day_of_fiscal_year,
    case when month(calendar_date) = 6 and day(calendar_date) = 30 then 1 else 0 end as is_last_day_of_fiscal_year,

    -- Fiscal Quarter Flags
    case
        when (month(calendar_date) in (7, 10, 1, 4) and day(calendar_date) = 1)
            then 1
        else 0
    end as is_first_day_of_fiscal_quarter,

    case
        when (month(calendar_date) in (9, 12, 3, 6) and calendar_date = last_day(calendar_date))
            then 1
        else 0
    end as is_last_day_of_fiscal_quarter,

    -- US Holiday flag (example - would need to be expanded)
    case
        when month(calendar_date) = 1 and day(calendar_date) = 1 then 'New Year''s Day'
        when month(calendar_date) = 7 and day(calendar_date) = 4 then 'Independence Day'
        when month(calendar_date) = 12 and day(calendar_date) = 25 then 'Christmas Day'
        -- Add more holidays as needed
    end as us_holiday,

    -- Is holiday flag
    case when us_holiday is not null then 1 else 0 end as is_holiday,

    -- Season (Northern Hemisphere)
    case
        when
            (month(calendar_date) = 12 and day(calendar_date) >= 21)
            or month(calendar_date) in (1, 2)
            or (month(calendar_date) = 3 and day(calendar_date) < 20)
            then 'Winter'
        when
            (month(calendar_date) = 3 and day(calendar_date) >= 20)
            or month(calendar_date) in (4, 5)
            or (month(calendar_date) = 6 and day(calendar_date) < 21)
            then 'Spring'
        when
            (month(calendar_date) = 6 and day(calendar_date) >= 21)
            or month(calendar_date) in (7, 8)
            or (month(calendar_date) = 9 and day(calendar_date) < 22)
            then 'Summer'
        when
            (month(calendar_date) = 9 and day(calendar_date) >= 22)
            or month(calendar_date) in (10, 11)
            or (month(calendar_date) = 12 and day(calendar_date) < 21)
            then 'Fall'
    end as season,

    -- Rolling Periods
    dateadd('DAY', -1, calendar_date) as previous_day,
    dateadd('DAY', 1, calendar_date) as next_day,
    dateadd('MONTH', -1, calendar_date) as previous_month_date,
    dateadd('MONTH', 1, calendar_date) as next_month_date,
    dateadd('YEAR', -1, calendar_date) as previous_year_date,
    dateadd('YEAR', 1, calendar_date) as next_year_date,

    -- Time-Series Analysis Support
    -- Trailing period start dates
    dateadd('DAY', -30, calendar_date) as trailing_30_day_start,
    dateadd('DAY', -90, calendar_date) as trailing_90_day_start,
    dateadd('DAY', -180, calendar_date) as trailing_180_day_start,
    dateadd('DAY', -365, calendar_date) as trailing_365_day_start,

    -- Rolling period end dates
    dateadd('DAY', -1, calendar_date) as rolling_1day_end,
    dateadd('DAY', -7, calendar_date) as rolling_7day_end,
    dateadd('DAY', -28, calendar_date) as rolling_28day_end,
    dateadd('DAY', -30, calendar_date) as rolling_30day_end,
    dateadd('DAY', -90, calendar_date) as rolling_90day_end,
    dateadd('DAY', -180, calendar_date) as rolling_180day_end,
    dateadd('DAY', -365, calendar_date) as rolling_365day_end,

    -- Same day last week/month/year (for easy week-over-week, month-over-month, year-over-year comparisons)
    dateadd('DAY', -7, calendar_date) as same_day_last_week,
    dateadd('MONTH', -1, calendar_date) as same_day_last_month,
    dateadd('YEAR', -1, calendar_date) as same_day_last_year,

    -- Prior period same length
    dateadd('DAY', -dayofyear(calendar_date), calendar_date) as prior_ytd_end,
    dateadd('DAY', -day(calendar_date), calendar_date) as prior_mtd_end,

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

    -- Date Calculations
    -- Julian day calculation for Snowflake (days since 1970-01-01)
    datediff('DAY', '1970-01-01'::date, calendar_date) as days_since_epoch,

    -- Unix timestamp (seconds since 1970-01-01)
    datediff('SECOND', '1970-01-01'::timestamp, calendar_date::timestamp) as unix_timestamp,

    -- Date 'age' relative to current date
    datediff('DAY', calendar_date, current_date()) as days_from_current_date

from date_spine
order by calendar_date
