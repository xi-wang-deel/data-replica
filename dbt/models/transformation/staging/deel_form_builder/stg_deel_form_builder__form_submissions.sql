-- stg_deel_form_builder__form_submissions.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_form_builder',
    unique_key = 'form_submission_id',
    tags = ['hourly']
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

        created_at,
        updated_at,
        _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_form_builder', 'form_submissions') }}
    where
        _fivetran_deleted = false
)

select *
from final
