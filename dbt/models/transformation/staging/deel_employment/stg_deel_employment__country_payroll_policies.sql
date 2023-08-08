-- stg_deel_employment__country_payroll_policies.sql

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
        id as country_payroll_policies_id,

        -- Strings
        country,

        -- Numerics
        registration_lead_time,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_employment', 'country_payroll_policies') }}
    where _fivetran_deleted = false
)

select *
from final
