-- stg_deel_wiki__pages.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_wiki',
    unique_key = 'page_id',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as page_id,
        creatorid as page_creator_id,
        owner_user_id as page_owner_id,
        authorid as page_author_id,
        owner_group_id as page_owner_group_id,
        kb_deleted_by as page_deleted_by_user_id,
        hash as page_hash,

        -- Strings
        trim(title) as page_title,
        {{ nullify('description') }} as page_description,
        contenttype as page_content_type,
        editorkey as page_editor_key,
        localecode as page_locale_code,
        path as page_path,

        -- Numerics
        views as total_page_views,

        -- Booleans
        ispublished as is_page_published,
        isprivate as is_page_private,
        iff(kb_deleted_at is not null, true, false) as is_page_deleted,
        preventscraping as is_page_scraping_prevented,

        -- Dates

        -- Timestamps
        createdat::timestamp_tz as page_created_at,
        updatedat::timestamp_tz as page_updated_at,
        try_to_date(publishstartdate) as page_publish_start_date,
        try_to_date(publishenddate) as page_publish_end_date,
        kb_deleted_at as page_deleted_at,
        flow_published_at::timestamp_tz as _fivetran_synced, -- To be removed: This key was kept for downstream backward compatibility
        flow_published_at::timestamp_tz as _record_synced_at,


        -- Semi-structured data
        content as page_content,
        render as page_html_render,
        split(page_path, '/') as page_path_array

    from {{ source('wikijs_public_stream', 'pages') }}
    where "_meta/op" != 'd'
)

select *
from final
