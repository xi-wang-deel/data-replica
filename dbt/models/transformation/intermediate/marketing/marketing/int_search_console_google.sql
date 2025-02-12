-- int_search_console_google

{{ config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['salesforce']
) }}

{% set content_pages = ('/blog', '/glossary', '/glosario', '/glossario', '/begrippenlijst', '/events', '/eventos', '/evenements', '/evenementen', '/conteudo', '/case-studies') %}

with keywords_stats as (
    select * from {{ ref('stg_google_search_console_deel__keyword_page_report') }}
),

keyword_product_category_mapping as (
    select * from {{ ref('search_keywords_business_units_product_code_mapping') }}
),

countries as (
    select * from {{ ref('stg_seeds_countries') }}
),

aggregated as (
    select
        traffic_date,
        coalesce(c.deel_region, 'no_region_attributed') as region,
        coalesce(c.sub_region, 'no_sub_region_attributed') as sub_region,
        coalesce(c.alpha_2, 'no_country_attributed') as country_code,
        keyword,
        'google' as traffic_source,
        iff(
            {% for content_page in content_pages %}
                page like '%{{ content_page }}%'
                {% if not loop.last %} or {% endif %}
            {% endfor %}
            , 'content', 'website'
        ) as marketing_program,
        sum(num_organic_clicks) as num_organic_clicks,
        sum(num_organic_impressions) as num_organic_impressions
    from keywords_stats as ks
    left join countries as c
        on ks.iso_country_code_3 = c.alpha_3
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['agg.traffic_date',
                                    'agg.traffic_source',
                                    'agg.marketing_program',
                                    'agg.country_code',
                                    'agg.keyword'
                                    ]
                                      ) }} as unique_key,
        agg.traffic_date,
        agg.traffic_source,
        agg.region,
        agg.sub_region,
        agg.country_code,
        agg.marketing_program,
        iff(agg.marketing_program = 'content', 'content', 'website') as marketing_team,
        coalesce(nullif(kpcm.business_unit, 'other'), 'no_business_unit_attributed') as business_unit,
        coalesce(nullif(kpcm.primary_product_code, 'other'), 'no_primary_product_attributed') as primary_product_code,
        agg.keyword,
        agg.num_organic_clicks,
        agg.num_organic_impressions
    from aggregated as agg
    left join keyword_product_category_mapping as kpcm
        on agg.keyword = kpcm.keyword
)

select * from final
