{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_website',
    tags = ['hourly']
) }}

select
    heap_user_id as user_id,
    heap_session_id as session_id,
    heap_page_path as page_path,
    pageview_timestamp as page_viewed_at
from {{ ref('pageviews') }}
where heap_domain = 'wiki.deel.network'
