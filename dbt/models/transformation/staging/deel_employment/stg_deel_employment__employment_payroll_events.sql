-- stg_deel_employment__employment_payroll_events.sql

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
        id as employment_payroll_event_id,
        employment_id,
        payroll_event_id,

        -- Strings
        created_by,
        lower(employee_status) as employee_status,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ ref('deel_employment__employment_payroll_events_snapshot') }}
    where
        _fivetran_deleted = false
        and dbt_valid_to is null

)

select *
from final
