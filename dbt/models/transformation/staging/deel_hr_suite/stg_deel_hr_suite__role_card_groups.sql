-- stg_deel_hr_suite__role_card_groups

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
        id as role_card_group_id,

        -- IDs
        updated_by_hris_organization_user_id,
        organization_id,
        created_from_role_card_group_template_id,
        created_by_hris_organization_user_id,

        -- Strings
        richtext_description,
        name,
        visibility_type_slug,

        -- Numerics
        position,

        -- Booleans
        is_template,
        is_active,

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at,
        deleted_at::timestamp_tz as deleted_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'role_card_groups') }}
    where "_meta/op" != 'd'
)

select *
from final
