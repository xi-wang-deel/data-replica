-- stg_deel_employment__global_ledger_report_payroll_events.sql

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
        {{ dbt_utils.generate_surrogate_key(['payroll_event_id','global_ledger_report_id']) }} as unique_key,
        payroll_event_id,
        global_ledger_report_id

        -- Strings
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        -- Semi-structured data

    from {{ source('deel_employment', 'global_ledger_report_payroll_events') }}
    where _fivetran_deleted = false
)

select *
from final
