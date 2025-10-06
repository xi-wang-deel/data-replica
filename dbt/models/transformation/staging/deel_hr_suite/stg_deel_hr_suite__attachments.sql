-- stg_deel_hr_suite__attachments

{{
  config(
    materialized = 'view',
    schema = 'deel_hr_suite',
    unique_key = 'attachment_id',
    tags = ['daily', 'deel_hr_suite', 'engage']
  )
}}

with final as (
    select
        -- IDs
        id as attachment_id,
        attachable_id,
        created_by_hris_organization_user_id,

        -- Strings
        attachment_type_slug,
        file_name,
        file_content_type,
        file_key,
        lower(attachable_type) as attachable_type,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

    from {{ source('deel_hr_suite_stream', 'attachments') }}
    where
        "_meta/op" != 'd'
)

select *
from final
