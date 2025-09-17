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
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

        -- Semi-structured data

    from {{ source('deel_employment_stream', 'payroll_event_steps') }}
    where "_meta/op" != 'd'
)

select *
from final
