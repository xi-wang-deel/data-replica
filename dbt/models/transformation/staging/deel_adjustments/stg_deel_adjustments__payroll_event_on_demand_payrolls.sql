-- stg_deel_adjustments__payroll_event_on_demand_payrolls.sql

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
        id as payroll_event_on_demand_payroll_id,
        on_demand_payroll_id,
        payroll_event_id,

        -- Strings
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at::timestamp_tz as created_at

    from
        {{ source('deel_adjustments_stream', 'payroll_event_on_demand_payrolls') }}
    where "_meta/op" != 'd'
)

select *
from final
