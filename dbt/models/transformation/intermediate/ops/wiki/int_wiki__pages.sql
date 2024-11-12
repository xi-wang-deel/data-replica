-- int_wiki_pages.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_wiki',
    unique_key = 'page_id',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        page_id,
        page_creator_id,
        page_owner_id,
        page_author_id,
        page_owner_group_id,
        page_deleted_by_user_id,
        page_hash,

        -- Strings
        page_title,
        page_description,
        page_content_type,
        page_path,
        page_path_array[0]::string as root_folder,
        page_path_array[1]::string as main_folder,
        page_path_array[2]::string as sub_folder,

        -- Numerics
        total_page_views,

        -- Booleans
        is_page_published,
        is_page_private,
        is_page_deleted,
        is_page_scraping_prevented,

        -- Dates

        -- Timestamps
        page_created_at,
        page_updated_at,
        page_publish_start_date,
        page_publish_end_date,
        page_deleted_at



        -- Semi-structured data

    from {{ ref('stg_deel_wiki__pages') }}
)

select *
from final
where
    is_page_deleted = false
    and page_title not in ('Open Deel Home Page', 'Home')
