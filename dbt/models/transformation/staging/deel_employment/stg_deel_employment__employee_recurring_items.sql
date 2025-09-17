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
        try_to_number(amount::varchar) as amount,

        -- Booleans
        is_active,

        -- Dates
        start_date,
        end_date,

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_employment_stream', 'employee_recurring_items') }}
    where "_meta/op" != 'd'
)

select *
from final
