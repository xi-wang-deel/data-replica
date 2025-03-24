-- stg_paid_platforms__stackadapt_campaign.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        id as campaign_id,
        lower(name) as campaign_name
    from {{ source('stackadapt','campaign') }}
    where
        _fivetran_deleted = false
)

select * from final
