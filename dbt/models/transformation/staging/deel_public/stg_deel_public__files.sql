-- stg_deel_public__files.sql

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
        id as file_id,
        uploaderid as uploader_id,

        -- Strings
        key as public_file_key,
        contenttype as content_type,
        originalfilename as original_file_name,
        comment,
        uploadertype as uploader_type,

        -- Numerics

        -- Booeleans

        -- Dates

        -- Timestamps
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at

    from {{ source('deel_public_stream', 'files') }}
    where "_meta/op" != 'd'
)

select *
from final
