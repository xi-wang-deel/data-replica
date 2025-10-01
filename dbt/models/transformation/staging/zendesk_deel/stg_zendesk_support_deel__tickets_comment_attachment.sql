-- stg_zendesk_support_deel__tickets_comment_attachment.sql

{{ config(
    materialized = 'table',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with ticket_comments_attachments_base as (
    select
        tc.id as ticket_comment_id,
        tca.value:id::number as attachment_id,
        tca.value:file_name::varchar as file_name,
        tca.value:content_url::varchar as content_url,
        tca.value:content_type::varchar as content_type,
        tca.value:mapped_content_url::varchar as mapped_content_url,
        tca.value:malware_scan_result::varchar as malware_scan_result,
        tca.value:size::number as size,
        tca.value:width::number as width,
        tca.value:height::number as height,
        tca.value:inline::boolean as inline,
        tca.value:deleted::boolean as deleted,
        tca.value:malware_access_override::boolean as malware_access_override,
        tc.flow_published_at
    from {{ source('zendesk_support_stream', 'ticket_comments') }} as tc,
        lateral flatten(input => tc.attachments) as tca
    where
        tc.attachments != []
        and tc.attachments is not null
),

final as (
    select
        -- IDs
        tca.attachment_id,
        tca.ticket_comment_id,

        -- Strings
        tca.file_name as attachment_name,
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
        tca.flow_published_at::timestamp_tz as fivetran_synced,
        tca.flow_published_at::timestamp_tz as synced_at

        -- Semi-structured data

    from ticket_comments_attachments_base as tca
)

select *
from final
