-- stg_zendesk_support_deel__tickets_comment_attachment.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select     --- This is for every channel but chats (chats come from API request zendesk_chats endpoint)

        -- IDs
        tca.id as attachment_id,
        tca.ticket_comment_id,

        -- Strings
        file_name as attachment_name,
        tca.content_url,
        tca.mapped_content_url,
        tca.content_type,
        tca.malware_scan_result,


        -- Numerics
        tca.size as attachment_size,
        tca.width as attachment_width,
        tca.height as attachment_height,

        -- Booleans
        tca.inline as is_inline,
        tca.deleted as is_deleted,
        tca.malware_access_override as is_malware_override,

        -- Dates

        -- Timestamps
        tca._fivetran_synced as fivetran_synced

        -- Semi-structured data

    from {{ source('zendesk_support', 'ticket_comment_attachment') }} as tca
)

select *
from final
