-- stg_deel_employment__payroll_event_versions.sql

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
        {{ dbt_utils.generate_surrogate_key(['payroll_event_id','version']) }} as unique_key,
        payroll_event_id,
        submitted_by,
        approved_by,
        rejected_by,
        published_by,

        -- Strings
        status,
        rejection_reason,

        -- Numerics
        version,

        -- Booleans

        -- Dates

        -- Timestamps
        submitted_at,
        approved_at,
        rejected_at,
        published_at

        -- Semi-structured data

    from {{ source('deel_employment', 'payroll_event_versions') }}
    where _fivetran_deleted = false
)

select *
from final
