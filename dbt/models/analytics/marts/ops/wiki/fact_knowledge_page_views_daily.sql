-- fact_knowledge_page_views_daily

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_wiki',
    unique_key = 'unique_key',
    tags = ['daily']
  )
}}

with internal as (

    select
        unique_key,
        reporting_date,
        page_id,
        page_title,
        page_path,
        page_description,
        'internal' as origin,
        event_source as channel,
        'internal' as page_type,
        null as country_name,
        page_view_count
    from {{ ref('int_wiki_page_views_daily') }}
    where is_page_deleted = false

),

external as (

    select
        unique_key,
        reporting_date,
        page_id,
        page_title,
        page_path,
        page_description,
        'external' as origin,
        'knowledge_hub' as channel,
        page_type,
        country_name,
        page_view_count
    from {{ ref('int_knowledge_page_views_daily') }}

),

final as (

    select *
    from internal
    union all
    select *
    from external

)

select *
from final
