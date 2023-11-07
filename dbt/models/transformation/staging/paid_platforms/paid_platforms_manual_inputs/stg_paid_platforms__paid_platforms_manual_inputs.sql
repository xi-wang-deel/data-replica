-- stg_paid_platforms__paid_platforms_manual_inputs.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        try_to_date(date, 'YYYY-MM-DD') as traffic_date,
        source as platform_source,
        medium as platform_medium,
        campaign as campaign_name,
        ad as ad_name,
        click as num_clicks,
        impression as num_impressions,
        cost
    from {{ source('google_sheets', 'paid_platforms_manual_inputs') }}
)

select * from final
