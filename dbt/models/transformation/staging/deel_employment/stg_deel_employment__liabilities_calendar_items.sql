-- stg_deel_employment__liabilities_calendar_items.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as liabilities_calendar_item_id,
        liabilities_calendar_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates
        due_date::timestamp_tz as due_date,
        accrual_period_start_date::timestamp_tz as accrual_period_start_date,
        accrual_period_end_date::timestamp_tz as accrual_period_end_date,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_employment_stream', 'liabilities_calendar_items') }}
    where
        "_meta/op" != 'd'
)

select *
from final
