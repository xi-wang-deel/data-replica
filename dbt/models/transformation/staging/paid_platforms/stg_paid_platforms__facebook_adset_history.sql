-- stg_paid_platforms__facebook_adset_history

{{ config(
    materialized = 'view',
    schema = 'marketing',
    tags = ['google']
    )
}}

with source as (
    select * from {{ source('facebook_ads','ad_set_history') }}
),

renamed as (
    select
        id as campaign_id,
        name as campaign_name,
        updated_time as updated_at
    from source
)

select * from renamed
