-- fact_third_party_liabilities_calendar.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['c.liabilities_calendar_id', 'i.liabilities_calendar_item_id']) }} as unique_key,
        c.liabilities_calendar_id,
        c.third_party_id,
        c.name as libailities_calendar_name,
        c.is_active as is_calendar_active,
        c.created_at as calendar_created_at,
        c.updated_at as calendar_updated_at,
        i.liabilities_calendar_item_id,
        i.due_date as calendar_item_due_date,
        i.accrual_period_start_date,
        i.accrual_period_end_date,
        i.created_at as calendar_item_created_at,
        i.updated_at as calendar_item_updated_at
    from {{ ref('stg_deel_employment__liabilities_calendars') }} as c
        left join {{ ref('stg_deel_employment__liabilities_calendar_items') }} as i
            on c.liabilities_calendar_id = i.liabilities_calendar_id
)

select *
from final
