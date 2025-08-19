-- stg_deel_hr_suite__role_card_levels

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
        id as role_card_level_id,

        -- IDs
        role_card_id,
        updated_by_hris_organization_user_id,
        created_by_hris_organization_user_id,
        career_leveling_framework_level_id,

        -- Strings
        richtext_description,
        name,
        label,

        -- Numerics
        seniority_level_position,
        position,

        -- Booleans

        -- Dates

        -- Timestamps
        deleted_at::timestamp_tz as deleted_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'role_card_levels') }}
    where "_meta/op" != 'd'
)

select *
from final
