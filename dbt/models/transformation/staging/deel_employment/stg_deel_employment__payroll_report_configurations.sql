-- stg_deel_employment__payroll_report_configurations.sql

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
        id as payroll_report_configurations_id,
        payroll_report_column_id,
        payroll_legal_entity_id,
        icp_id,

        -- Strings
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_employment', 'payroll_report_configurations') }}
    where _fivetran_deleted = false
)

select *
from final
