-- fact_wiki_page_views.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_wiki',
    unique_key = 'page_view_id',
    tags = ['daily']
  )
}}

with wiki_users as (
    select *
    from {{ ref('stg_deel_wiki__users') }}
),


final as (
    select
        -- IDs
        pv.page_view_id,
        pv.page_id,
        pv.user_id,

        -- Strings

        -- Numerics
        wu.user_name as page_viewer_name,
        pv.total_user_page_views_in_admin,
        pv.total_user_page_views_in_extension,
        pv.total_user_page_views_in_wiki,

        -- Booleans

        -- Dates

        -- Timestamps
        pv.last_viewed_by_user_at


        -- Semi-structured data

    from {{ ref('stg_deel_wiki__page_views') }} as pv
        left join wiki_users as wu
            on pv.user_id = wu.user_id
    where pv.user_id is not null
)

select *
from final
