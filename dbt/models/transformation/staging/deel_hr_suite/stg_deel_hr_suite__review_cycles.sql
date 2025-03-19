-- stg_deel_hr_suite__review_cycles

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
        id as review_cycle_id,

        -- IDs
        recent_editor_hris_organization_user_id,
        organization_id,
        created_by_hris_organization_user_id,
        versioned_review_cycle_id,
        published_by_hris_organization_user_id,
        duplicated_from_id,
        lineage_uuid,

        -- Strings
        title,
        description,

        -- Numerics
        repetition_frequency,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        _fivetran_synced,
        published_at,
        starts_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'review_cycles') }}
    where _fivetran_deleted = false
)

select *
from final
