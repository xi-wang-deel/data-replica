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
        sum(search_console.clicks) as clicks
    from
        {{ source('google_search_console', 'keyword_page_report') }} as search_console
        left join {{ ref('dim_country') }} as country
            on search_console.country = lower(country.alpha_3)
    group by 1, 2, 3, 4, 5, 6, 7
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['date', 'country', 'device', 'keyword', 'page', 'position']) }} as pk,
        *
    from base
)

select * from final
