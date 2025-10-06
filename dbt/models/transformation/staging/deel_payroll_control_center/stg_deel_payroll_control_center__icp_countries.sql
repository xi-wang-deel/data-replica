-- stg_deel_payroll_control_center__icp_countries.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_control_center',
    tags = ['hourly']
) }}


with final as (
    select
        -- IDs
        id as icp_country_id,
        icp_id,

        -- Strings
        country,

        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_control_center', 'icp_countries') }}
    where _fivetran_deleted = false
)

select *
from final
