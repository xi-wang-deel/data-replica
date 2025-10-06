-- stg_deel_ats__job_posting_publications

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
        id as job_posting_publications_id,

        -- IDs
        job_location_id,
        organization_id,
        job_board_id,
        current_state_id,
        applicable_external_job_board_id,
        updated_by_hris_organization_user_id,
        job_employment_type_id,
        external_reference_id,
        job_posting_id,
        created_by_hris_organization_user_id,

        -- Strings
        experience_level_slug,
        external_url,
        workplace_location_enum,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        expires_at::timestamp_tz as expires_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi-structured data
        parse_json(category_slugs::varchar) as category_slugs

        -- Other

    from {{ source('deel_ats_stream', 'job_posting_publications') }}
    where "_meta/op" != 'd'
)

select *
from final
