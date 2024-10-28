-- dim_date.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['daily'],
    schema = 'utils'
) }}

with final as (
    select
        date,
        date_time,
        year,
        quarter,
        month,
        month_name,
        day_name,
        week_of_year,
        day,
        day_of_week,
        day_of_year,
        first_day_of_week,
        last_day_of_week,
        first_day_of_month,
        last_day_of_month,
        first_day_of_quarter,
        last_day_of_quarter,
        first_day_of_year,
        last_day_of_year,
        is_weekend,
        is_week_last_day_or_now,
        is_month_last_day_or_now,
        is_quarter_last_day_or_now,
        is_year_last_day_or_now
    from {{ ref('int_date') }}
)

select *
from final
order by 1 asc
