-- stg_paid_platforms__peoplemanagingpeople.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['bi_daily']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key([
            'day',
            'listicle_name'
            ]
        ) }} as unique_key,
        day as traffic_date,
        listicle_name,
        clicks as num_clicks,
        impressions as num_impressions,
        media_cost_original_ as cost
    from
        {{ source('email', 'peoplemanagingpeople') }}
    qualify row_number() over (partition by day, listicle_name order by _fivetran_synced desc) = 1
)

select * from final
