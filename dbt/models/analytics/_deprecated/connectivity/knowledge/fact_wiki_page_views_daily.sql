-- fact_wiki_page_views_daily

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_wiki',
    unique_key = 'unique_key',
    tags = ['daily'],
    enabled = false
  )
}}

with final as (

    select
        unique_key,
        reporting_date,
        page_id,
        event_source,
        page_title,
        page_description,
        page_path,
        page_view_count,
        is_page_published,
        is_page_deleted,
        is_page_private

    from {{ ref('int_wiki_page_views_daily') }}

)

select *
from final
