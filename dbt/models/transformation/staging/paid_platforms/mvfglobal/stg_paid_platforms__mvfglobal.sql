-- stg_paid_platforms__mvfglobal.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        date as traffic_date,
        campaign as campaign_name,
        clicks as num_clicks,
        spend as cost
    from {{ source('email', 'mvfglobal') }}
)

select * from final
