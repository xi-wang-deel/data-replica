{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

--DR-2859 raw click stats of urls in gated assets
select
    heap_session_time::date as session_date,
    split_part(landing_page, '/', 2) as destination_url,
    channel,
    utm_campaign as campaign,
    count(heap_session_id) as session_count
--from transformation.dbt_heap.base_sessions
from
    {{ ref('base_sessions') }}
where utm_source = 'gated_assets'
    and utm_medium = 'pdf'
group by 1,2,3,4
