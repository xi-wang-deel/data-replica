-- int_hubspot_touchpoints

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
) }}

{% set start_date = '2025-03-10' %}

-- demos and contents
with hubspot_form_submissions as (
    select * from {{ ref('int_hubspot_form_submission_events') }}
    where
        event_action is not null
        and event_date >= '{{ start_date }}'
),

-- in-person mrkt& partner events + partner webinars
hubspot_marketing_events as (
    select * from {{ ref('int_hubspot_marketing_events') }}
    where
        event_action is not null
        and event_date >= '{{ start_date }}'
),

-- TO BE CHANGED to custom events
hubspot_list_memberships as (
    select * from {{ ref('int_hubspot_list_memberships_events') }}
    where
        event_action is not null
        and event_date >= '{{ start_date }}'
),

-- TO BE CHANGED
hubspot_deel_webinar_events as (
    select * from {{ ref('int_hubspot_webinar_events') }}
    where
        event_action is not null
        and event_date >= '{{ start_date }}'
),

navattic_demos as (
    select * from {{ ref('stg_hubspot_deel__event_flow_started') }}
    where
        event_flow_name is not null
        and event_date >= '{{ start_date }}'
),

unioned as (
    select
        hubspot_id,
        utm_campaign,
        utm_medium,
        utm_source,
        utm_content,
        utm_term,
        utm_place,
        content_name,
        content_funnel_type,
        products_of_interest,
        event_action,
        event_category,
        null as event_engagement_level,
        event_label,
        event_date,
        event_at,
        event_at as created_at
    from hubspot_form_submissions

    union all

    select
        hubspot_id,
        utm_campaign,
        utm_medium,
        utm_source,
        utm_content,
        utm_term,
        null as utm_place,
        null as content_name,
        null as content_funnel_type,
        products_of_interest,
        event_action,
        event_category,
        event_engagement_level,
        event_label,
        event_date,
        event_at,
        created_at
    from hubspot_marketing_events

    union all

    select
        hubspot_id,
        null as utm_campaign,
        event_category as utm_medium,
        null as utm_source,
        null as utm_content,
        null as utm_term,
        null as utm_place,
        null as content_name,
        null as content_funnel_type,
        null as products_of_interest,
        event_action,
        event_category,
        null as event_engagement_level,
        event_label,
        event_date,
        event_at,
        event_at as created_at
    from hubspot_deel_webinar_events

    union all
    
    select
        hubspot_id,
        null as utm_campaign,
        null as utm_medium,
        null as utm_source,
        null as utm_content,
        null as utm_term,
        null as utm_place,
        null as content_name,
        null as content_funnel_type,
        null as products_of_interest,
        event_action,
        event_category,
        null as event_engagement_level,
        event_label,
        event_date,
        event_at,
        event_at as created_at
    from hubspot_list_memberships

    union all
    
    select
        hubspot_id,
        null as utm_campaign,
        null as utm_medium,
        null as utm_source,
        null as utm_content,
        null as utm_term,
        null as utm_place,
        null as content_name,
        null as content_funnel_type,
        null as products_of_interest,
        'page_clicked' as event_action,
        'navattic_demo' as event_category,
        null as event_engagement_level,
        event_project_name as event_label,
        event_date,
        event_at,
        event_at as created_at
    from navattic_demos
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['hubspot_id', 'event_action', 'event_category', 'event_engagement_level', 'event_label', 'event_at']) }} as unique_key,
        *
    from unioned
)

select * from final
