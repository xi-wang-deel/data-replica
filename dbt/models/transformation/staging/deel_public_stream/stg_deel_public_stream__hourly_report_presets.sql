-- stg_deel_public_stream__hourly_report_presets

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
        id as hourly_report_preset_id,

        -- IDs
        organization_id,
        work_statement_id,
        hourly_report_root_preset_id,
        contract_id,
        public_id,

        -- Strings
        attachment_filename,
        title,
        "_meta/op" as meta_op,
        description,
        attachment_key,

        -- Numerics
        rate,

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data


        -- Other
        flow_published_at,
        created_at,
        attachment_updated_at,
        updated_at

    from {{ source('deel_public_stream', 'hourly_report_presets_live') }}
    where "_meta/op" != 'd'
)

select *
from final
