-- stg_hubspot_deel__content_downloads

{{
  config(
    materialized = 'table',
    schema = 'hubspot_deel',
    tags = ['salesforce']
  )
}}

with raw as (
    select distinct
        -- IDs
        objectid as hubspot_id,

        -- Strings
        lower(property_funnel_type) as funnel_type,
        lower(nullif(property_product_page, ';')) as products_of_interest,
        lower(property_url) as page_url,
        parse_url(page_url, 1) as page_url_struct,
        page_url_struct:path::string as page_path,
        page_url_struct:parameters:utm_campaign::varchar as utm_campaign,
        page_url_struct:parameters:utm_medium::varchar as utm_medium,
        page_url_struct:parameters:utm_source::varchar as utm_source,
        page_url_struct:parameters:utm_content::varchar as utm_content,
        page_url_struct:parameters:utm_term::varchar as utm_term,
        page_url_struct:parameters:campaign_name::varchar as campaign_name,
        regexp_substr(page_path, '/([^/]+)/?$', 1, 1, '', 1) as content_name,

        -- Timestamps
        occurredat as downloaded_at
    from {{ source('hubspot_deel_data_share', 'events_content_download_v5') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['hubspot_id', 'content_name' ,'downloaded_at']) }} as unique_key,
        *
    from raw
)

select * from final
