-- stg_paid_platforms__blind_reports.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    enabled = False
  )
}}

with traffic as (
    select
        try_to_date(date, 'MM/DD/YY') as traffic_date,
        country as country_name,
        line_item as campaign_name,
        _line as line,
        ad_server_clicks as num_clicks,
        replace(ad_server_impressions, ',')::int as num_impressions,
        ad_server_cpm_and_cpc_revenue_ as cost
    from
        {{ source('email', 'blind_reports') }}
    where date != 'Total' and date is not null
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key([
            'traffic_date',
            'country_name',
            'campaign_name',
            'line'
            ]
        ) }} as unique_key,
        *
    from traffic
)

select * from final
