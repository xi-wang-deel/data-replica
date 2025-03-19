-- stg_deel_hr_suite__questions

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
        id as question_id,

        -- IDs
        created_by_hris_organization_user_id,
        lineage_uuid,
        versioned_question_id,
        recent_editor_hris_organization_user_id,
        organization_id,
        published_by_hris_organization_user_id,
        duplicated_from_id,

        -- Strings
        text,
        description,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        published_at,
        updated_at,
        _fivetran_synced,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'questions') }}
    where _fivetran_deleted = false
)

select *
from final
