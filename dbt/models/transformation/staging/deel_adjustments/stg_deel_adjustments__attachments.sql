-- stg_deel_adjustments__attachments.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_adjustments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDS
        id as attachment_id,
        legacy_attachment_id,
        -- Strings
        file_key,
        path,
        name,
        type,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at::timestamp_tz as created_at
        -- Semi-structured data

    from
        {{ source('deel_adjustments_stream', 'attachments') }}
    where "_meta/op" != 'd'
)

select *
from final
