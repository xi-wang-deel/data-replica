-- int_utm_campaigns

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
) }}

{% set utm_medium_allowlist = (
    'free-company-profile', 'free-newsletter', 'contributed-content', 'email-sequence', 'email', 'intent-data', 'ooh', 'social', 'pdf',
     'course', 'webinar', 'tradeshow-sponsorship', 'tradeshow-attendance-only', 'event', 'hosted-deel-event', 'partner', 'in-app',
     'self-signup', 'organic-community', 'article', 'ctv', 'display', 'native-ads', 'paid-company-listing', 'paid-content-syndication',
     'paid-listicle', 'paid-lead-buy', 'paid-search', 'paid-social', 'paid-video', 'podcast', 'print-ad', 'sponsored-newsletter',
     'sponsored-post', 'int-content-synd', 'int-display', 'int-email', 'int-event', 'int-lead-buy', 'int-partner', 'int-social',
     'int-sponsored-newsletter', 'int-webinar', 'int-website')
%}

with sf_campaigns as (
    select
        utm_source,
        utm_medium,
        utm_campaign,
        min(coalesce(event_date, created_at)) as created_at,
        max(coalesce(event_date, created_at)) as last_seen_at
    from {{ ref('stg_salesforce_deel__campaign_members') }}
    -- filter as early as possible
    where
        created_at >= '2023-01-01'
        and (utm_source != 'braze' or utm_source is null) /* filter out braze to avoid double counting of touchpoints */
        and utm_medium in {{ utm_medium_allowlist }}
    group by all
),

website_sessions as (
    select
        utm_source,
        utm_medium,
        utm_campaign,
        min(session_started_at) as created_at,
        max(session_started_at) as last_seen_at
    from {{ ref('int_website_sessions') }}
    -- filter as early as possible
    where
        utm_source != 'braze' /* filter out braze to avoid double counting of touchpoints */
        and utm_medium in {{ utm_medium_allowlist }}
    group by all
),

unioned as (
    select * from sf_campaigns
    union
    select * from website_sessions
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['utm_source',
                                    'utm_medium',
                                    'utm_campaign'
                                    ]
        ) }} as unique_key,
        lower(utm_source) as utm_source,
        lower(utm_medium) as utm_medium,
        null as campaign_id,
        lower(utm_campaign) as campaign_name,
        lower(utm_campaign) as campaign_join_key,
        min(created_at) as created_at,
        max(last_seen_at) as last_seen_at
    from unioned
    group by all
)

select * from final
