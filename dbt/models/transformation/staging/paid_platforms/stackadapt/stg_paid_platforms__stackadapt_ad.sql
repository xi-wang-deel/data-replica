-- stg_paid_platforms__stackadapt_ad

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['bi_daily']
  )
}}

with final as (
    select
        campaign_id,
        creative_id as ad_id
    from {{ source('stackadapt', 'campaign_creative') }}
    where
        _fivetran_deleted = false
)

select * from final
