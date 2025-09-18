-- int_hubspot_touchpoints

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
) }}

{% set start_date = '2025-03-10' %}

{% set primary_product_mapping = {
    'deel it': 'it',
    'deel engage': 'eng',
    'immigration': 'mob',
    'recruitment': 'eor',
    'us payroll': 'usp',
    'compensation': 'comp'
} %}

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

account_users as (
    select * from {{ ref('int_account_users') }}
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
        event_host,
        event_asset,
        products_of_interest,
        event_action,
        event_category,
        null as event_engagement_level,
        event_label,
        event_override_attribute,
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
        event_host,
        event_asset,
        products_of_interest,
        event_action,
        event_category,
        event_engagement_level,
        event_label,
        event_override_attribute,
        event_date,
        event_at,
        created_at
    from hubspot_marketing_events

    union all

    select
        hubspot_id,
        utm_campaign,
        utm_medium,
        utm_source,
        utm_content,
        utm_term,
        utm_place,
        null as content_name,
        event_host,
        event_asset,
        products_of_interest,
        event_action,
        event_category,
        null as event_engagement_level,
        event_label,
        event_override_attribute,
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
        null as event_host,
        event_asset,
        null as products_of_interest,
        event_action,
        event_category,
        null as event_engagement_level,
        event_label,
        event_override_attribute,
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
        null as event_host,
        event_asset,
        products_of_interest,
        event_action,
        event_category,
        null as event_engagement_level,
        event_project_name as event_label,
        event_override_attribute,
        event_date,
        event_at,
        event_at as created_at
    from navattic_demos
),

/* this a manual upload process prone to human errors;
    - sometimes list is uploaded days after the event date -> use created_at to catch these events
    - sometimes list is uploaded days before the real event date -> use event_at to catch these events.
*/
with_account_users as (
    select
        u.* replace (
            {% for i in range(primary_product_mapping|length) %}
            replace({% endfor %} products_of_interest -- noqa
            {% for key, value in primary_product_mapping.items() %}, '{{ key }}', '{{ value }}')
            {% endfor %}
        as products_of_interest),
        au.account_user_id,
        greatest_ignore_nulls(u.event_at, u.created_at, au.account_user_created_at) as last_modified_at
    from unioned as u
        inner join account_users as au
            on u.hubspot_id = au.hubspot_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(
            ['account_user_id', 'event_action', 'event_category', 'event_engagement_level', 'event_label', 'event_at']
        ) }} as unique_key,
        *
    from with_account_users
)

select * from final
