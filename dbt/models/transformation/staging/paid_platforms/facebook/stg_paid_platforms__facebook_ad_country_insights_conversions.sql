-- stg_paid_platforms__facebook_ad_country_insights_conversions

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
    )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key([
        'date',
        'ad_id',
        'action_type',
        '_fivetran_id'
        ]
        ) }} as unique_key,
        date as traffic_date,
        ad_id,
        action_type as platform_conversion,
        value as platform_conversion_value
    from {{ source('facebook_ads', 'ad_country_insights_conversions') }}
)

select * from final
