-- int_attribution_touchpoints.sql

{{ config(
    schema = "marketing",
    materialized = "view",
    tags = ["salesforce"]
) }}

with prospects as (
    select * from {{ ref('salesforce_prospects') }}
),

sf_campaigns as (
    select * from {{ ref('stg_salesforce_deel__campaigns') }}
),

sf_touches as (
    select *
    from {{ ref('stg_salesforce_deel__campaign_members') }}
    where created_at >= '2023-01-01'
),

heap_sessions as (
    select *
    from {{ ref('base_sessions') }}
    where heap_session_time >= '2023-01-01'
),

heap_touchpoints as (
    select
        prospects.lead_id,
        prospects.contact_id,
        'heap' as touchpoint_source,
        heap_sessions.utm_source,
        heap_sessions.utm_medium,
        heap_sessions.utm_campaign,
        heap_sessions.utm_content,
        heap_sessions.utm_term,
        null as sf_campaign_id,
        null as sf_campaign_name,
        null as sf_campaign_type,
        null as downloads,
        heap_sessions.heap_session_time as touched_at
    from prospects
            join heap_sessions
                on prospects.heap_id = heap_sessions.heap_user_id
),

campaign_touchpoints as (
    select
        sf_touches.lead_id,
        sf_touches.contact_id,
        'salesforce' as touchpoint_source,
        sf_touches.utm_source,
        sf_touches.utm_medium,
        sf_touches.utm_campaign,
        sf_touches.utm_content,
        sf_touches.utm_term,
        sf_campaigns.campaign_id as sf_campaign_id,
        sf_campaigns.campaign_name as sf_campaign_name,
        sf_campaigns.campaign_type as sf_campaign_type,
        case when sf_campaigns.is_download_campaign then 1 end as downloads,
        sf_touches.created_at as touched_at
    from sf_touches
        join sf_campaigns
            on sf_touches.campaign_id = sf_campaigns.campaign_id
    where sf_campaigns.campaign_type != 'Operational'
),

unioned as (
    select * from campaign_touchpoints
    union
    select * from heap_touchpoints
)

select
    {{ dbt_utils.surrogate_key(['contact_id',
                                'lead_id',
                                'touchpoint_source',
                                'touched_at',
                                'utm_source',
                                'utm_medium',
                                'utm_content',
                                'utm_term',
                                'utm_campaign'
                                ]
                                ) }} as touchpoint_id,
    *,
    datediff('days',
         lag(touched_at) over (partition by coalesce(contact_id, lead_id) order by touched_at),
         touched_at) as days_since_last_touch
from unioned
