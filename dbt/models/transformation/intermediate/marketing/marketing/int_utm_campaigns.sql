-- int_utm_campaigns

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
) }}


-- Main sources are the ones that are already covered from their own sources: int_paid_platform_campaigns, int_email_campaigns, Braze campaigs. 
{% set main_sources =
    ('bing', 'capterra', 'youtube', 'google', 'facebook', 'linkedin', 'peoplemanagingpeople', 'quora', 'tiktok', 'mvf-global', 'stackadapt', 'yahoo-ads', 'taboola', 'thetradedesk')
%}

with sf_campaigns as (
    select
        utm_source,
        utm_medium,
        utm_campaign,
        min(coalesce(event_date, created_at)) as created_at,
        max(coalesce(event_date, created_at)) as last_seen_at
    from {{ ref('stg_salesforce_deel__campaign_members') }}
    -- Filter out the main sources as they are already covered
    where created_at >= '2023-01-01'
        and (utm_source not in {{ main_sources }} or utm_source is null)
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
    -- Filter out the main sources as they are already covered
    where utm_source not in {{ main_sources }}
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
        utm_source,
        utm_medium,
        null as campaign_id,
        utm_campaign as campaign_name,
        utm_campaign as campaign_join_key,
        -- campaign name/utm_campaign part 6 is 'campaign details' of which part 2 is 'target'
        coalesce(split_part(split_part(utm_campaign, '_', 6), '-', 2) = 'abm', false) as is_abm_campaign,
        -- campaign name part 3 is 'campaign type'
        coalesce(split_part(utm_campaign, '_', 3) = 'searchbrand', false) as is_searchbrand_type,
        {{ dbt_utils.generate_surrogate_key(['utm_medium', 'is_searchbrand_type', 'is_abm_campaign']) }}
            as marketing_program_unique_key,
        created_at,
        last_seen_at
    from unioned
    -- keep the latest record for each campaing-source pair
    qualify row_number() over (
        partition by campaign_join_key, utm_source order by last_seen_at desc
    ) = 1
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

final as (  -- TODO: remove utm_medium, created_at, last_seen_at once old models are deprecated
    select
        {{ dbt_utils.generate_surrogate_key(['campaign_join_key', 'utm_source']) }} as unique_key,
        *
    from with_marketing_programs
)

select * from final
