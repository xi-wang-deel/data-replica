{{ config(
    materialized = "table",
    schema = "heap",
    tags = ["hourly", "heap"]
) }}

select
    user_id as heap_user_id,
    event_id as heap_event_id,
    time as pageview_timestamp,
    domain as heap_domain,
    path as heap_page_path,
    session_id as heap_session_id,
    session_time as heap_session_timestamp,
    library as heap_library,
    platform as heap_operation_system,
    device_type as heap_device_type,
    browser as heap_browser,
    country as heap_country,
    region as heap_region,
    city as heap_city,
    ip as heap_ip,
    referrer as heap_referrer,
    landing_page as heap_landing_page,
    landing_page_query as heap_landing_page_query,
    utm_source as heap_utm_source,
    utm_campaign as heap_utm_campaign,
    utm_medium as heap_utm_medium,
    utm_term as heap_utm_term,
    utm_content as heap_utm_content,
    query as heap_domain_query,
    hash as heap_page_hash,
    title as heap_page_title,
    heap_previous_page
from
    {{ source('heap', 'pageviews') }}