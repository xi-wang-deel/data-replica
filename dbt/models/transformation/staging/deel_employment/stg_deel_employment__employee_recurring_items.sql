-- stg_deel_employment__employee_recurring_items.sql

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
        id as employee_recurring_item_id,
        employment_id,
        payroll_report_column_id,

        -- Strings
        frequency,

        -- Numerics
        amount,

        -- Booleans
        is_active,

        -- Dates
        start_date,
        end_date,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_employment', 'employee_recurring_items') }}
    where _fivetran_deleted = false
)

select *
from final
