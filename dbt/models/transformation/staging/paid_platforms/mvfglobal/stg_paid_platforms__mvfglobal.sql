-- stg_paid_platforms__mvfglobal.sql

{{ config(
    materialized = 'table',
    schema = 'paid_platforms_deel',
    tags = ['bi_daily']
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
    -- filter out the file that has the wrong format and data
    where _file != 'Deel Daily Reporting 2025-07-29T0839.csv'
    qualify row_number() over (partition by date, campaign order by _fivetran_synced desc) = 1
)

select * from final
