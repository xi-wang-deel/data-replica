-- fact_wiki_pages.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_wiki',
    unique_key = 'page_id',
    tags = ['daily']
  )
}}

with wiki_users as (
    select *
    from {{ ref('stg_deel_wiki__users') }}
),

wiki_groups as (
    select *
    from {{ ref('stg_deel_wiki__groups') }}
),

page_tags as (
    select
        pt.page_id,
        listagg(distinct t.tag, ', ') within group (order by t.tag) as tags_list
    from {{ ref('stg_deel_wiki__page_tags') }} as pt
        left join {{ ref('stg_deel_wiki__tags') }} as t
            on pt.tag_id = t.tag_id
    group by 1
),

final as (
    select
        -- IDs
        p.page_id,
        p.page_creator_id,
        p.page_owner_id,
        p.page_author_id,
        p.page_owner_group_id,
        p.page_deleted_by_user_id,
        p.page_hash,

        -- Strings
        p.page_title,
        p.page_description,
        p.page_content_type,
        owner_group.group_name as owner_group_name,
        owners.user_name as owner_name,
        creator.user_name as creator_name,
        author.user_name as author_name,
        deletor.user_name as deleted_by_name,
        pt.tags_list,

        p.page_path,

        -- Numerics
        p.total_page_views,

        -- Booleans
        p.is_page_published,
        p.is_page_private,
        p.is_page_deleted,
        p.is_page_scraping_prevented,

        -- Dates

        -- Timestamps
        p.page_created_at,
        p.page_updated_at,
        p.page_publish_start_date,
        p.page_publish_end_date,
        p.page_deleted_at



        -- Semi-structured data



    from {{ ref('stg_deel_wiki__pages') }} as p
        left join wiki_groups as owner_group
            on p.page_owner_group_id = owner_group.group_id
        left join wiki_users as owners
            on p.page_owner_id = owners.user_id
        left join wiki_users as creator
            on p.page_creator_id = creator.user_id
        left join wiki_users as author
            on p.page_creator_id = author.user_id
        left join wiki_users as deletor
            on p.page_owner_id = deletor.user_id
        left join page_tags as pt
            on p.page_id = pt.page_id
)

select *
from final
where
    is_page_deleted = false
    and page_title not in ('Open Deel Home Page', 'Home')
