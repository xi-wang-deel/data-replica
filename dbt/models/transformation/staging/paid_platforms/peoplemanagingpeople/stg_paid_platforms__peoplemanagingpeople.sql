-- stg_paid_platforms__peoplemanagingpeople.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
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
    where _file != 'Deel Daily Report-B126637R953947J276704485-20250219-20250219.csv'
)

select * from final
