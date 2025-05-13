-- stg_deel_public_stream__hourly_report_root_presets

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as hourly_report_root_preset_id,

        -- IDs
        public_id,
        organization_id,

        -- Strings
        "_meta/op" as meta_op,
        title,
        status,
        attachment_key,
        description,
        attachment_filename,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data


        -- Other
        attachment_updated_at,
        flow_published_at,
        updated_at,
        created_at

    from {{ source('deel_public_stream', 'hourly_report_root_presets_live') }}
    where "_meta/op" != 'd'
)

select *
from final
