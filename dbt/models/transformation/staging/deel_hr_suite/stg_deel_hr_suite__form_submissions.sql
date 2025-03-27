-- stg_deel_hr_suite__form_submissions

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
        id as form_submission_id,

        -- IDs
        hris_organization_user_id,
        form_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced,
        updated_at,
        submitted_at,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'form_submissions') }}
    where _fivetran_deleted = false
)

select *
from final
