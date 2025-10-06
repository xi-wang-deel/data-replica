-- stg_deel_cdd__cdd_documents

{{
  config(
    materialized = 'view',
    schema = 'deel_cdd',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as cdd_document_id,

        -- IDs
        cdd_core_id,
        organization_id,
        cdd_user_id,

        -- Strings
        s3_key,
        document_type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at,

        -- Semi-structured data
        parse_json(meta::varchar) as meta

        -- Other

    from {{ source('deel_cdd_stream', 'cdd_documents') }}
    where
        "_meta/op" != 'd'
        and
        deleted_at is null
)

select *
from final
