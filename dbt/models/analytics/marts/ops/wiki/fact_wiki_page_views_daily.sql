-- fact_wiki_page_views_daily

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_wiki',
    unique_key = 'unique_key',
    tags = ['daily']
  )
}}

with page_views as (

    select
        event_created_at::date as reporting_date,
        page_id,
        event_source,
        count(*) as page_view_count
    from {{ ref('stg_deel_wiki__page_events') }}
    where event_type = 'view'
    group by 1, 2, 3

),

pages as (

    select
        page_id,
        page_title,
        page_description,
        page_path,
        is_page_published,
        is_page_deleted,
        is_page_private
    from {{ ref('stg_deel_wiki__pages') }}

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['page_views.reporting_date', 'page_views.page_id', 'page_views.event_source']) }} as unique_key,
        page_views.reporting_date,
        page_views.page_id,
        page_views.event_source,
        pages.page_title,
        pages.page_description,
        pages.page_path,
        page_views.page_view_count,
        pages.is_page_published,
        pages.is_page_deleted,
        pages.is_page_private

    from page_views
        inner join pages on page_views.page_id = pages.page_id

)

select *
from final
