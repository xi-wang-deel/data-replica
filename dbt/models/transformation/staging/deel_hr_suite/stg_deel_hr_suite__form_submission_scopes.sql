-- stg_deel_hr_suite__form_submission_scopes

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
        id as form_submission_scope_id,

        -- IDs
        form_submission_id,
        scopeable_id,

        -- Strings
        scopeable_type_slug,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        created_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'form_submission_scopes') }}
    where _fivetran_deleted = false
)

select *
from final
