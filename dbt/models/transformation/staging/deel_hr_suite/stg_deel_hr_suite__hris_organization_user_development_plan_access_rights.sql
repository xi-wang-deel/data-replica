-- stg_deel_hr_suite__hris_organization_user_development_plan_access_rights

{{
  config(
    materialized = 'view',
    schema = 'deel_hr_suite',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as development_plan_access_rights_id,
        -- IDs
        hris_organization_user_development_plan_id,
        organization_id,
        hris_organization_user_id,

        -- Strings
        access_type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'hris_organization_user_development_plan_access_rights') }}
    where _fivetran_deleted = false
)

select *
from final
