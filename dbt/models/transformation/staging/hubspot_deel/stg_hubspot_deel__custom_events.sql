-- stg_hubspot_deel__custom_events

{{ config(
   materialized = 'view',
   schema = 'hubspot_deel',
   tags = ['salesforce']
 )
}}


with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['id', 'object_id']) }} as unique_key,
        id as event_id,
        object_id as hubspot_id,

        -- Strings
        lower(property_event_status) as event_status,
        lower(property_event_name) as event_name,
        lower(property_engagement_level) as event_engagement_level,
        lower(property_event_type) as event_type,
        lower(property_funnel_type) as funnel_type,
        lower(property_hs_page_title) as page_title,
        case
        when event_type = 'content_downloaded'
            then funnel_type
        when event_type in ('deel_hosted_event', 'tradeshow', 'partner_tradeshow', 'partner_webinar', 'partner_event', 'webinar', 'self_signup', 'in_app_signup') then event_type
        end as event_category,
        case
            when event_status = 'attended' and event_category in ('deel_hosted', 'tradeshow', 'partner_tradeshow', 'partner_webinar', 'partner_event')
                then 'event_attended'
            when event_status = 'registered' and event_category = 'partner_webinar'
                then 'event_registered'
            when event_status = 'viewed_on_demand' and event_category = 'webinar'
                then 'event_watched'
            when event_category in ('bofu', 'mofu', 'tofu') then 'content_downloaded'
            when event_category in ('in_app', 'self_signup') then 'signup_completed'
            when event_category = 'content_syndication' then 'content_syndication_engaged'
        end as event_action,

       -- Timestamps
       occurred_at as event_at
   from {{ source('hubspot_deel', 'custom_event') }}
)

select * from final
