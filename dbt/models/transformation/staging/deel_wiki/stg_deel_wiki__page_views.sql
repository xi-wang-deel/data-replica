-- stg_deel_wiki__page_views.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_wiki',
    unique_key = 'page_view_id',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as page_view_id,
        page_id,
        user_id,

        -- Strings

        -- Numerics
        view_count_admin as total_user_page_views_in_admin,
        view_count_extension as total_user_page_views_in_extension,
        view_count_wiki as total_user_page_views_in_wiki,

        -- Booleans

        -- Dates

        -- Timestamps
        last_viewed_at as last_viewed_by_user_at,
        _fivetran_synced


        -- Semi-structured data

    from {{ source('wiki_deel', 'page_views') }}
    where _fivetran_deleted = false
)

select *
from final
