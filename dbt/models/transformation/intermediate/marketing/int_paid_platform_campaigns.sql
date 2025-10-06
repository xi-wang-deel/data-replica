-- int_paid_platform_campaigns

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['bi_daily']
) }}

{% set main_paid_sources =
    ('bing', 'capterra', 'youtube', 'google', 'facebook', 'linkedin', 'peoplemanagingpeople', 'quora', 'tiktok', 'mvf-global', 'stackadapt', 'yahoo-ads', 'taboola', 'thetradedesk')
%}

-- int_paid_platforms gets data int_paid_platforms_salesforce_campaigns which includes some dirty data. get exclusively the main paid sources for quality data
with paid_platforms as (
    select *
    from {{ ref('int_paid_platforms') }}
    -- get only the main paid sources
    where platform_source in {{ main_paid_sources }}
),

cleaned as (
    select
        platform_source as utm_source,
        marketing_program,
        marketing_team,
        campaign_id::varchar as campaign_id,
        campaign_name,
        campaign_join_key,
        min(traffic_date) as created_at,
        max(traffic_date) as last_seen_at
    from paid_platforms
    group by all
    -- campaign names change overtime, get the latest record for each campaign-source pair
    qualify row_number() over (
        partition by campaign_join_key, utm_source order by campaign_id::varchar asc, last_seen_at desc
    ) = 1
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['campaign_join_key', 'utm_source']) }} as unique_key,
        *
    from cleaned
)

select * from final
