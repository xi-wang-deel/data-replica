-- stg_deel_ats__job_postings

{{
  config(
    materialized = 'view',
    schema = 'deel_ats',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as job_postings_id,

        -- IDs
        created_by_hris_organization_user_id,
        updated_by_hris_organization_user_id,
        organization_id,
        application_form_id,
        job_id,

        -- Strings
        status_enum,
        richtext_description,
        title,

        -- Numerics

        -- Booleans
        is_visible_on_career_page,
        is_compensation_visible,
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        deleted_at,
        updated_at,
        created_at,
        published_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats', 'job_postings') }}
    where _fivetran_deleted = false
)

select *
from final
