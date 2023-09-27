-- stg_deel_employment__employees.sql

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
        id as employee_id,
        profile_id,
        address_id,

        -- Strings
        first_name,
        last_name,
        middle_name,
        preferred_name,
        nationality,
        marital_status,
        mobile_phone,
        home_phone,

        -- Numerics
        -- Booleans
        -- Dates

        birth_date,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_employment', 'employees') }}
    where _fivetran_deleted = false
)

select *
from final
