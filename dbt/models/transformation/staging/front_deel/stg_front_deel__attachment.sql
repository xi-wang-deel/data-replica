-- stg_front_deel__attachment.sql

{{ config(
    materialized = 'view',
    schema = 'front',
    tags = ['front']
) }}

with final as (
    select
        -- IDs
        a.message_id,

        -- Strings
        a.filename as attachment_file_name,
        a.url as attachment_url,
        a.content_type as attachment_type,


        -- Numerics
        a.index as attachment_index_in_message,
        a.size as attachment_size,

        -- Booleans
        a.is_inline as is_attachment_in_line,
        -- Dates

        -- Timestamps
        a._fivetran_synced as fivetran_synced

        -- Semi-structured data

    from {{ source('front_deel', 'attachment') }} as a
)

select *
from final
