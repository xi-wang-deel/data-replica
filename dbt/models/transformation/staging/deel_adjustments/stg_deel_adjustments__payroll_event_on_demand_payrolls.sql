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
        created_at

    from
        {{ source('deel_adjustments', 'payroll_event_on_demand_payrolls') }}
    where _fivetran_deleted = false
)

select *
from final
