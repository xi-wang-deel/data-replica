-- int_knowledge_page_views_daily

{{
  config(
    materialized = 'table',
    schema = 'deel_wiki',
    tags = ['daily']
  )
}}

with events as (

    select
        event_at::date as reporting_date,
        try_to_number(regexp_substr(page_path, '[0-9]+$')) as page_id,
        ltrim(page_path, '/') as clean_page_path
    from {{ ref('stg_amplitude__events') }}
    where
        event_type = 'Page View'
        and page_path like '/knowledge-hub/%'
        and is_deel_internal is distinct from true -- exclude internal users

),

aggregated as (

    select
        reporting_date,
        page_id,
        clean_page_path as page_path,
        initcap(replace(
            regexp_substr(page_path, '^knowledge-hub/country/([^/]+)', 1, 1, 'e', 1),
            '%20',
            ' '
        )) as country_name,
        case
            when regexp_substr(clean_page_path, '[0-9]+$') is not null then 'article'
            when clean_page_path like 'knowledge-hub/country/%' then 'country'
            when clean_page_path in ('knowledge-hub/main', 'knowledge-hub') then 'main'
            else 'unknown'
        end as page_type,
        count(*) as page_view_count
    from events
    group by all

),

pages as (

    select
        page_id,
        page_title,
        page_description,
        page_path as wiki_page_path
    from {{ ref('stg_deel_wiki__pages') }}
    where is_page_deleted = false

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['aggregated.reporting_date', 'aggregated.page_path', 'aggregated.page_type']) }} as unique_key,
        aggregated.reporting_date,
        aggregated.page_id,
        aggregated.page_path,
        aggregated.page_type,
        aggregated.country_name,
        aggregated.page_view_count,
        pages.page_title,
        pages.page_description
    from aggregated
        left join pages on aggregated.page_id = pages.page_id

)

select *
from final
