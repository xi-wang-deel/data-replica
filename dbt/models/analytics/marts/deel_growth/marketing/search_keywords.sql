{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["daily"]
) }}

with base as (
    select
        search_console.date,
        country.name as country,
        lower(search_console.device) as device,
        search_console.position,
        search_console.keyword,
        case when search_console.keyword ilike '%deel%' then 'deel' else 'other' end as keyword_group,
        split_part(search_console.page, 'deel.com/', 2) as page,
        sum(search_console.impressions) as impressions,
        sum(search_console.clicks) as clicks,
        null as google_cost,
        null as bing_cost
    from
        {{ source('google_search_console', 'keyword_page_report') }} as search_console
        left join {{ ref('dim_country') }} as country
            on search_console.country = lower(country.alpha_3)
    {{ dbt_utils.group_by(7) }}
),

bing_costs as (
    select
        daily.traffic_date,
        history.keyword,
        sum(daily.cost) as cost
    from
        {{ ref('stg_paid_platforms__bing_keyword_performance_daily_report') }} as daily
        left join {{ ref('stg_paid_platforms__bing_keyword_history') }} as history
            on
                daily.keyword_id = history.keyword_id
                and history.rank_descending = 1
    group by 1, 2
),

google_costs as (
    select
        traffic_date,
        keyword,
        sum(cost) as cost
    from {{ ref('stg_paid_platforms__google_keyword_view') }}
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
