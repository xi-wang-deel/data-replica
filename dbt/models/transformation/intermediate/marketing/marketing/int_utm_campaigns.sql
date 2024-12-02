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

marketing_programs as (
    select * from {{ ref('int_marketing_programs') }}
),

unioned as (
    select * from sf_campaigns
    union
    select * from website_sessions
),

base as (
    select
        lower(utm_source) as utm_source,
        lower(utm_medium) as utm_medium,
        null as campaign_id,
        lower(utm_campaign) as campaign_name,
        lower(utm_campaign) as campaign_join_key,
        -- campaign name/utm_campaign part 6 is 'campaign details' of which part 2 is 'target'
        coalesce(lower(split_part(split_part(utm_campaign, '_', 6), '-', 2)) = 'abm', false) as is_abm_campaign,
        -- campaign name part 3 is 'campaign type'
        coalesce(lower(split_part(utm_campaign, '_', 3)) = 'searchbrand', false) as is_searchbrand_type,
        {{ dbt_utils.generate_surrogate_key(['utm_medium', 'utm_source', 'is_searchbrand_type', 'is_abm_campaign']) }} as marketing_program_unique_key,
        created_at,
        last_seen_at
    from unioned
),

with_marketing_programs as (
    select
        b.utm_source,
        b.utm_medium,
        coalesce(mp.marketing_program, 'no_marketing_program_attributed') as marketing_program,
        coalesce(mp.marketing_team, 'no_marketing_team_attributed') as marketing_team,
        b.campaign_id,
        b.campaign_name,
        b.campaign_join_key,
        min(created_at) as created_at,
        max(last_seen_at) as last_seen_at
    from base as b
        left join marketing_programs as mp
            on b.marketing_program_unique_key = mp.unique_key
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['utm_source',
                                    'utm_medium',
                                    'campaign_join_key',
                                    'marketing_program'
                                    ]
        ) }} as unique_key, -- TODO: remove utm_medium once old models are deprecated
        *
    from with_marketing_programs
)

select * from final
