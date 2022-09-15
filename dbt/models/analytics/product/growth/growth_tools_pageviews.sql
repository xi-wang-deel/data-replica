{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product", "tags"]
) }}

select
    heap_user_id,
    heap_event_id,
    pageview_timestamp,
    heap_domain,
    heap_page_path,
    heap_session_id,
    heap_session_timestamp,
    heap_library,
    heap_operation_system,
    heap_device_type,
    heap_browser,
    heap_country,
    heap_region,
    heap_city,
    heap_ip,
    heap_referrer,
    heap_landing_page,
    heap_landing_page_query,
    heap_utm_source,
    heap_utm_campaign,
    heap_utm_medium,
    heap_utm_term,
    heap_utm_content,
    heap_domain_query,
    heap_page_hash,
    heap_page_title,
    heap_previous_page
from
    {{ ref('pageviews') }}
where (heap_domain = 'www.deel.com' or heap_domain like '%deel.team%')
and heap_page_path in ('/employee-cost-calculator', '/salary-insights', '/employment-comparison', '/take-home-pay-calculator', '/benefits-tool')