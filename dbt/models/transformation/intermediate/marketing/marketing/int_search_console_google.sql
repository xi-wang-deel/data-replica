-- int_search_console_google

{{ config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['salesforce']
) }}

{% set content_pages = ('%blog%', '%glossary%', '%glosario%', '%glossario%', '%begrippenlijst%', '%events%', '%eventos%', '%evenements%', '%evenementen%', '%conteudo%', '%case-studies%') %}

with keywords_stats as (
    select * from {{ ref('stg_google_search_console_deel__keyword_page_report') }}
),

keyword_product_category_mapping as (
    select * from {{ ref('stg_google_sheets_deel__search_keywords_product_code_mapping') }}
),

countries as (
    select * from {{ ref('stg_seeds_countries') }}
),

aggregated as (
    select
        traffic_date,
        coalesce(c.deel_region, 'no_region_attributed') as region,
        coalesce(c.sub_region, 'no_sub_region_attributed') as sub_region,
        iff(page_path like any {{ content_pages }}, 'content', 'website') as marketing_program,
        -- marketing_program 'content' and 'website' has also marketing_team as 'content' and 'website'
        marketing_program as marketing_team,
        coalesce(nullif(kpcm.business_unit, 'other'), 'no_business_unit_attributed') as business_unit,
        coalesce(nullif(kpcm.primary_product_code, 'other'), 'no_primary_product_attributed') as primary_product_code,
        'google' as traffic_source,
        'no_funnel_stage_attributed' as funnel_stage,
        'no_segment_attributed' as segment,
        sum(num_organic_clicks) as num_organic_clicks,
        sum(num_organic_impressions) as num_organic_impressions
    from keywords_stats as ks
    left join keyword_product_category_mapping as kpcm
        on ks.keyword = kpcm.keyword
    left join countries as c
        on ks.iso_country_code_3 = c.alpha_3
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(
            ['traffic_date', 'funnel_stage', 'marketing_program', 'marketing_team', 'traffic_source',
            'business_unit', 'primary_product_code', 'segment', 'region', 'sub_region']
        ) }} as unique_key,
        traffic_date,
        region,
        sub_region,
        traffic_source,
        funnel_stage,
        segment,
        marketing_program,
        marketing_team,
        business_unit,
        primary_product_code,
        num_organic_clicks,
        num_organic_impressions
    from aggregated
)

select * from final
