-- stg_deel_employments_stream__employment_payroll_events

{{
  config(
    materialized = 'view',
    schema = 'deel_employments_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as employment_payroll_event_id,

        -- IDs
        employment_id,
        payroll_event_id,

        -- Strings
        employee_status,
        created_by,
        "_meta/op" as meta_op,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        created_at,
        updated_at,
        flow_published_at

    from {{ source('deel_employment_stream', 'employment_payroll_events_live') }}
    where "_meta/op" != 'd'
)

select *
from final
