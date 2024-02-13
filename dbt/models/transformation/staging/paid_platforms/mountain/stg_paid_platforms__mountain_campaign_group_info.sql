-- stg_paid_platforms__mountain_campaign_group_info.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        campaign_id,
        name as campaign_name
    from {{ source('mountain', 'campaign_group_info') }}
    qualify row_number() over (partition by name order by day desc) = 1
)

select * from final
