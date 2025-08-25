-- stg_deel_form_builder__form_revisions.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_form_builder',
    unique_key = 'form_revision_id',
    tags = ['hourly','test-tag']
  )
}}

with final as (
    select
        -- IDs
        id as form_revision_id,
        form_id,


        -- Strings
        version,
        status,
        title,
        subtitle,


        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_form_builder_stream', 'form_revisions') }}
    where
        "_meta/op" != 'd'
)

select *
from final
