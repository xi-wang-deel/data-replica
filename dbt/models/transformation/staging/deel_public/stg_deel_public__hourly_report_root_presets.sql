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
        created_at,
        updated_at,
        attachment_updated_at

    from {{ source('deel_public', 'hourly_report_root_presets') }}
    where
        _fivetran_deleted = false
)

select *
from final
