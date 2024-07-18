-- stg_paid_platforms__mvfglobal.sql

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
            'campaign'
            ]
        ) }} as unique_key,
        date as traffic_date,
        campaign as campaign_name,
        clicks as num_clicks,
        spend as cost
    from {{ source('email', 'mvfglobal') }}
    qualify row_number() over (partition by date, campaign order by _fivetran_synced desc) = 1
)

select * from final
