-- stg_deel_adjustments__payroll_event_adjustments

{{
  config(
    materialized = 'view',
    schema = 'deel_adjustments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as payroll_event_adjustment_id,
        adjustment_id,
        payroll_event_id,
        -- Strings
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at::timestamp_tz as created_at
    -- Semi-structured data
    from
        {{ source('deel_adjustments_stream', 'payroll_event_adjustments') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
