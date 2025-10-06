-- stg_deel_public__worker_document_files

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select

        --IDs
        id as worker_document_file_id,
        null::number as worker_document_requirement_id,
        file_id,
        null::number as profile_id,
        null::number as hris_profile_id,

        -- Strings

        -- Numerics

        -- Booeleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        null::timestamp_tz as archived_at

    from {{ source('deel_public_stream', 'worker_document_files') }}
    where "_meta/op" != 'd'
)

select *
from final
