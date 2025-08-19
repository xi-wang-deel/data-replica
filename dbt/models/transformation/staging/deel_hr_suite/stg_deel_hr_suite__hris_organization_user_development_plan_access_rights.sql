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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'hris_organization_user_development_plan_access_rights') }}
    where "_meta/op" != 'd'
)

select *
from final
