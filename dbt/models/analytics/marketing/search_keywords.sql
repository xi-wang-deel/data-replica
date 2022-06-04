{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

select
    sc.date,
    c.name as country,
    lower(sc.device) as device,
    sc.keyword,
    case when sc.keyword ilike '%deel%' then 'deel' else 'other' end as keyword_group,
    split_part(sc.page, 'deel.com/', 2) as page,
    sum(sc.impressions) as impressions,
    sum(sc.clicks) as clicks
from --raw.google_search_console.keyword_page_report sc
    {{ source('google_search_console', 'keyword_page_report') }} sc
left join --analytics.dbt.dim_country c
        {{ ref('dim_country') }} c
    on sc.country = lower(c.alpha_3)
group by 1,2,3,4,5,6