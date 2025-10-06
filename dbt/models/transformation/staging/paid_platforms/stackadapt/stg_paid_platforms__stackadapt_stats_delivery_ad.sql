-- stg_paid_platforms__stackadapt_stats_delivery_ad

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['bi_daily']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['date', 'native_ad_id']) }} as unique_key,
        date as traffic_date,
        native_ad_id as ad_id,
        nativead as ad_name,
        click as num_clicks,
        imp as num_impressions,
        cost
    from {{ source('stackadapt','stats_delivery_native_ad') }}
    where
        _fivetran_deleted = false
)

select * from final
