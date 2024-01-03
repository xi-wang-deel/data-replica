-- stg_deel_payroll_control_center__profile.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_control_center',
    tags = ['hourly']
    )
}}


with final as (
    select
        -- IDs
        id as profile_id,
        public_id,
        icp_id,
        user_id,

        -- Strings
        profile_type,
        name,
        first_name,
        last_name,
        email,
        username,


        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_control_center', 'profile') }}
    where _fivetran_deleted = false
)

select *
from final
