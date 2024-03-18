-- stg_deel_employment__payroll_adjustments.sql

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
        id as payroll_adjustments_id,
        payroll_event_to_be_adjusted_id,
        payroll_event_to_make_adjustment_in_id,

        -- Strings
        reason,

        -- Numerics

        -- Booleans
        is_period_aggregated,

        -- Dates

        -- Timestamps
        created_at,
        updated_at
        -- Semi-structured data

    from {{ source('deel_employment', 'payroll_tax_adjustments') }}
    where _fivetran_deleted = false
)

select *
from final
