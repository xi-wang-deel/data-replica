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
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        deleted_at::timestamp_tz as deleted_at,
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,
        published_at::timestamp_tz as published_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats_stream', 'job_postings') }}
    where "_meta/op" != 'd'
)

select *
from final
