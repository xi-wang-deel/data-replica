-- int_utm_campaigns.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
) }}

with attribution as (
    select * from {{ ref('int_attribution') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['utm_source',
                                    'utm_medium',
                                    'utm_campaign'
                                    ]
        ) }} as unique_key,
        utm_source,
        utm_medium,
        case when utm_medium in ('google', 'bing') then utm_campaign end as campaign_id,
        lower(case when utm_medium not in ('google', 'bing') then utm_campaign end) as campaign_name,
        utm_campaign as campaign_join_key,
        min(touched_at) as created_at,
        max(touched_at) as last_seen_at
    from attribution
    where
        utm_medium in (
            'free-company-profile', 'free-newsletter', 'contributed-content', 'email-sequence', 'email', 'intent-data', 'ooh', 'social', 'pdf',
            'course', 'webinar', 'tradeshow-sponsorship', 'tradeshow-attendance-only', 'event', 'hosted-deel-event', 'partner', 'in-app',
            'self-signup', 'organic-community', 'article', 'ctv', 'display', 'native-ads', 'paid-company-listing', 'paid-content-syndication',
            'paid-listicle', 'paid-lead-buy', 'paid-search', 'paid-social', 'paid-video', 'podcast', 'print-ad', 'sponsored-newsletter',
            'sponsored-post', 'int-content-synd', 'int-display', 'int-email', 'int-event', 'int-lead-buy', 'int-partner', 'int-social',
            'int-sponsored-newsletter', 'int-webinar', 'int-website'
        )
    group by all
)

select * from final
