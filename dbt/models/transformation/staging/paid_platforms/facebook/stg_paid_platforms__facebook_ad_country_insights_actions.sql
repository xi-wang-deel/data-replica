-- stg_paid_platforms__facebook_ad_country_insights_actions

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
        action_type as platform_action,
        value as platform_action_value
    from {{ source('facebook_ads', 'ad_country_insights_actions') }}
)

select * from final
