-- int_utm_campaigns.sql

{{ config(
    schema = "marketing",
    materialized = "view",
    tags = ["salesforce"]
) }}

with attribution as (
    select * from {{ ref('int_attribution') }}
),

final as (
    select
        utm_source,
        utm_medium,
        case when utm_medium in ('google', 'bing') then utm_campaign end as campaign_id,
        case when utm_medium not in ('google', 'bing') then utm_campaign end as campaign_name,
        utm_campaign as campaign_join_key,
        min(touched_at) as created_at,
        max(touched_at) as last_seen_at
    from attribution
    where utm_medium in (
                         'organic', 'referral', 'nonpaid', 'article', 'free-company-profile', 'contributed-content', 'display',
                        'email-sequence', 'email', 'event-sponsored-ad', 'intent-data', 'native-ads', 'ooh', 'organic-social',
                        'paid-company-listing', 'paid-content-syndication', 'paid-listicle', 'paid-lead-buy', 'paid-search',
                        'paid-social', 'paid-video', 'pdf', 'podcast', 'sponsored-newsletter', 'sponsored-post', 'webinar',
                        'tradeshow', 'tradeshow-sponsorship', 'tradeshow-attendance-only', 'event', 'hosted-deel-event',
                        'partner', 'in-app', 'self-signup', 'organic-community'
                        )
    {{ dbt_utils.group_by(n=5) }}
)

select * from final
