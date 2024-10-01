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
        created_at
        -- Semi-structured data

    from
        {{ source('deel_adjustments', 'attachments') }}
    where _fivetran_deleted = false
)

select *
from final
