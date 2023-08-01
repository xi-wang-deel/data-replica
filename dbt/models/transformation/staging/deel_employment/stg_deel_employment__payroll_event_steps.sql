-- stg_deel_employment__payroll_event_steps.sql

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
        id as payroll_event_step_id,
        payroll_event_id,
        user_id,

        -- Strings
        action,
        to_state,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_employment', 'payroll_event_steps') }}
    where _fivetran_deleted = false
)

select *
from final
