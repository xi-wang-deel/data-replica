{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["daily"]
) }}

with google_keyword_page_report as (
    select * from {{ source('google_search_console', 'keyword_page_report') }}
),

dim_country as (
    select * from {{ ref('dim_country') }}
),

bing_daily_performance as (
    select * from {{ ref('stg_paid_platforms__bing_keyword_performance_daily_report') }}
),

bing_keyword_history as (
    select
        id as keyword_id,
        name as keyword,
        modified_time,
        rank() over (partition by keyword_id order by modified_time desc) as rank_descending
    from {{ ref('stg_paid_platforms__bing_keyword_history') }}
),

google_keyword_view as (
    select * from {{ ref('stg_paid_platforms__google_keyword_view') }}
),

base as (
    select
        gkpr.date,
        c.name as country,
        lower(gkpr.device) as device,
        gkpr.position,
        gkpr.keyword,
        case when gkpr.keyword ilike '%deel%' then 'deel' else 'other' end as keyword_group,
        split_part(gkpr.page, 'deel.com/', 2) as page,
        sum(gkpr.impressions) as impressions,
        sum(gkpr.clicks) as clicks,
        null as google_cost,
        null as bing_cost
    from
        google_keyword_page_report as gkpr
        left join dim_country as c
            on gkpr.country = lower(c.alpha_3)
    {{ dbt_utils.group_by(7) }}
),

bing_costs as (
    select
        bdp.traffic_date,
        bkh.keyword,
        sum(bdp.cost) as cost
    from
        bing_daily_performance as bdp
        left join bing_keyword_history as bkh
            on
                bdp.keyword_id = bkh.keyword_id
                and bkh.rank_descending = 1
    group by 1, 2
),

google_costs as (
    select
        traffic_date,
        keyword,
        sum(cost) as cost
    from google_keyword_view
    group by 1, 2
),

ad_costs as (
    select
        coalesce(google_costs.traffic_date, bing_costs.traffic_date) as date,
        null as country,
        null as device,
        null as position,
        coalesce(google_costs.keyword, bing_costs.keyword) as keyword,
        iff(coalesce(google_costs.keyword, bing_costs.keyword) ilike '%deel%', 'deel', 'other') as keyword_group,
        null as page,
        null as clicks,
        null as impressions,
        sum(google_costs.cost) as google_cost,
        sum(bing_costs.cost) as bing_cost
    from
        google_costs
        full outer join bing_costs
            on
                google_costs.traffic_date = bing_costs.traffic_date
                and google_costs.keyword = bing_costs.keyword
    {{ dbt_utils.group_by(n=7) }}
),

unioned as (
    select * from base
    union
    select * from ad_costs
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['date', 'country', 'device', 'keyword', 'page', 'position']) }} as pk,
        *
    from unioned
)

select * from final
