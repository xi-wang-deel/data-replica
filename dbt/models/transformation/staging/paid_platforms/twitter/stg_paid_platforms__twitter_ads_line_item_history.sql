-- stg_paid_platforms__twitter_ads_line_item_history.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        id as campaign_id,
        name as campaign_name,
        updated_at
    from {{ source('twitter_ads','line_item_history') }}
)

select * from final
