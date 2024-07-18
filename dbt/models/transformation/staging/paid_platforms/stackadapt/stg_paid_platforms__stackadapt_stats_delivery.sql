-- stg_paid_platforms__stackadapt_stats_delivery.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        _fivetran_id as fivetran_id,
        date as traffic_date,
        campaign_id,
        campaign_type,
        click as num_clicks,
        imp as num_impressions,
        cost
    from {{ source('stackadapt','stats_delivery') }}
    where
        type = 'campaign'
        and _fivetran_deleted = false
)

select * from final
