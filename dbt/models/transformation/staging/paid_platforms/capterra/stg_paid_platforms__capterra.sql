-- stg_paid_platforms__capterra

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with stg_capterra as (
    select
        date as traffic_date,
        location as country_name,
        lower(category_name) as category,
        sum(clicks) as num_clicks,
        sum(impressions) as num_impressions,
        sum(spend) as cost
    from {{ source('funnel__nig9bo63rtl_nmjzfyy', 'capterra') }}
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['traffic_date',
                                    'country_name',
                                    'category'
                                    ]
                                      ) }} as unique_key,
        *
    from stg_capterra
)

select * from final
