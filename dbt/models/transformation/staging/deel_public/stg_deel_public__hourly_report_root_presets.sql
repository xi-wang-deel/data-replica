-- stg_deel_public__hourly_report_root_presets.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as hourly_report_root_preset_id,
        public_id,
        organization_id,

        -- Strings
        title,
        description,
        status,
        attachment_key,
        attachment_filename,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        attachment_updated_at::timestamp_tz as attachment_updated_at

    from {{ source('deel_public_stream', 'hourly_report_root_presets') }}
    where
        "_meta/op" != 'd'
)

select *
from final
