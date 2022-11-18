{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["daily", "marketing"]
) }}

with base as (
select
    heap_session_time::date as session_date,
    case when landing_page ilike '%deel%' then 'deel'
         else split_part(landing_page, '/', 1)
    end as domain,
    country,
    split_part(landing_page, '/', 2) as destination_url,
    channel_group,
    channel,
    utm_source as source, --utm_source = 'gated_assets' for DR-2859
    utm_medium as medium, --utm_medium = 'pdf' for DR-2859
    utm_campaign as campaign,
    count(heap_session_id) as session,
    count(heap_user_id) as visitor
--from transformation.dbt_heap.base_sessions
from
    {{ ref('base_sessions') }}
where channel != 'internal_deel_testing'
group by 1,2,3,4,5,6,7,8,9
)

select
    concat(coalesce(b.session_date,'a'), coalesce(b.domain,'a'), coalesce(b.country,'a'), coalesce(b.destination_url,'a'),
        coalesce(b.channel,'a'),coalesce(b.source,'a'),coalesce(b.medium,'a'),coalesce(b.campaign,'a')) as pk,
    b.session_date,
    b.domain,
    b.country,
    b.destination_url,
    b.channel_group,
    b.channel,
    b.source,
    b.medium,
    b.campaign,
    sum(b.session) as session,
    sum(b.visitor) as visitor
from base b
group by 1,2,3,4,5,6,7,8,9,10