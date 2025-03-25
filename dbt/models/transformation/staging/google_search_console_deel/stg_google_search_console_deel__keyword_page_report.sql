-- stg_google_search_console_deel__keyword_page_report

{{ config(
    materialized = 'view',
    schema = 'google_search_console_deel',
    tags = ['salesforce']
) }}

select
    {{ dbt_utils.generate_surrogate_key([
        'date',
        'country',
        'keyword',
        'page',
        'search_type',
        'device'
        ]
    ) }} as unique_key,
    date as traffic_date,
    upper(country) as iso_country_code_3,
    -- deel vs "deel" keywords
    replace(keyword, '"', '') as keyword,
    site,
    page as page_url,
    parse_url(page, 1):path::string as page_path,
    search_type,
    device,
    clicks as num_organic_clicks,
    impressions as num_organic_impressions
from {{ source('google_search_console', 'keyword_page_report') }}