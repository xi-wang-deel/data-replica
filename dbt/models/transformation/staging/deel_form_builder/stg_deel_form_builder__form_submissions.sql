-- stg_deel_form_builder__form_submissions.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_form_builder',
    unique_key = 'form_submission_id',
    tags = ['hourly','test-tag']
  )
}}

with final as (
    select
        -- IDs
        id as form_submission_id,
        creator_profile_id as creator_profile_public_id,
        form_revision_id,
        organization_public_id,

        -- Strings
        status,


        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_form_builder_stream', 'form_submissions') }}
    where
        "_meta/op" != 'd'
)

select *
from final
