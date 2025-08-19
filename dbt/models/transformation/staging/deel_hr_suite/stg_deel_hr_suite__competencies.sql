-- stg_deel_hr_suite__competencies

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
        id as competency_id,

        -- IDs
        organization_id,
        updated_by_hris_organization_user_id,
        created_from_competency_template_id,
        created_by_hris_organization_user_id,

        -- Strings
        title,
        richtext_description,
        visibility_type_slug,

        -- Numerics

        -- Booleans
        is_active,
        is_template,

        -- Dates

        -- Timestamps
        archived_at::timestamp_tz as archived_at,
        last_activity_at::timestamp_tz as last_activity_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'competencies') }}
    where "_meta/op" != 'd'
)

select *
from final
