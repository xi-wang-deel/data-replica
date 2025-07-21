-- stg_paid_platforms__paid_platforms_manual_inputs.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['bi_daily']
  )
}}

with final as (
    select
        _row::number as unique_key,
        try_to_date(trim(date), 'YYYY-MM-DD') as traffic_date,
        source as platform_source,
        medium as platform_medium,
        campaign as campaign_name,
        ad as ad_name,
        replace(click, ',', '')::float as num_clicks,
        replace(impression, ',', '')::float as num_impressions,
        replace(replace(cost, ',', ''), '$', '')::float as cost
    from {{ source('google_sheets_inhouse_ingestion', 'paid_platforms_manual_inputs') }}
)

select * from final
