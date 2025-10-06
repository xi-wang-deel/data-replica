-- stg_google_sheets_deel__paid_platforms_campaign_name_mapping.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['bi_daily']
) }}

with final as (
    select
        -- Timestamps
        -- Strings
        utm_medium,
        utm_source,
        listicle_name,
        campaign_name,
        ad_name
    from
        {{ source('google_sheets_inhouse_ingestion', 'paid_platforms_campaign_name_mapping') }}
)

select
    {{ dbt_utils.generate_surrogate_key(['utm_medium', 'utm_source', 'listicle_name', 'campaign_name']) }} as unique_key,
    *
from final
