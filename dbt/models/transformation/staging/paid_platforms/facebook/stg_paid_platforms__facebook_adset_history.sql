-- stg_paid_platforms__facebook_adset_history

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
        updated_time as updated_at
    from {{ source('facebook_ads','ad_set_history') }}
)

select * from final
