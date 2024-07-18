-- stg_paid_platforms__bench_reports.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with traffic as (
    select
        try_to_date(date, 'YYYY-MM-DD') as traffic_date,
        right(message, 2) as iso_country_code_2,
        split_part(split_part(landing_page_url, 'utm_campaign=', 2), '&', 1) as campaign_name,
        platform,
        _line as line,
        clicks as num_clicks,
        impressions as num_impressions,
        cost as cost
    from {{ source('email', 'bench_reports') }}
    where
        date is not null
        and landing_page_url is not null
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key([
            'traffic_date',
            'iso_country_code_2',
            'campaign_name',
            'platform',
            'line'
            ]
        ) }} as unique_key,
        *
    from traffic
)

select * from final
