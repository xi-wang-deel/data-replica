-- int_account_user_events

{{ config(
   materialized = 'incremental',
   unique_key = 'unique_key',
   transient = false,
   schema = 'marketing',
   tags = ['salesforce']
 )
}}

-- Importing CTEs
with account_users as (
    select * from {{ ref('int_account_users') }}
),

amplitude_events as (
    select * from {{ ref('int_amplitude_account_user_events') }}
    where
        event_action is not null
    {% if is_incremental() %}
        and event_at > dateadd('day', -1, (select max(event_at)::date from {{ this }})) -- noqa
    {% endif %}
),

braze_events as (
    select * from {{ ref('int_braze_account_user_events') }}
    where
        event_action is not null
    {% if is_incremental() %}
        and event_at > dateadd('day', -1, (select max(event_at)::date from {{ this }})) -- noqa
    {% endif %}
),

/* this a manual upload process prone to human errors;
    - sometimes list is uploaded days after the event date -> use created_at to catch these events
    - sometimes list is uploaded days before the real event date -> use event_at to catch these events.
        there is event_at::date <= current_date in the upstream that filters out events from the future so they dont mess the incremental logic here.
        however when that date arrives, we need to catch these events as well.
*/
hubspot_events as (
    select * from {{ ref('int_hubspot_touchpoints') }}
    where
        event_action is not null
    {% if is_incremental() %}
        and (created_at > dateadd('day', -1, (select max(event_at)::date from {{ this }})) -- noqa
            or event_at > dateadd('day', -1, (select max(event_at)::date from {{ this }})) -- noqa
            )
    {% endif %}
),

hubspot_events_with_account_users as (
    select
        au.account_user_id,
        au.account_id,
        he.utm_campaign,
        he.utm_medium,
        he.utm_source,
        he.utm_content,
        he.utm_term,
        he.utm_place,
        he.event_category,
        he.event_action,
        he.event_label,
        he.event_engagement_level,
        he.products_of_interest as event_products_of_interest,
        he.event_at::timestamp_tz as event_at
    from hubspot_events as he
        inner join account_users as au
            on he.hubspot_id = au.hubspot_id
    -- include users with accepted email domains or personal email domains only for immigration demo events
    where au.has_excluded_email_domain = false
        or (he.event_category = 'demo' and he.products_of_interest = 'mob' and au.is_personal_email)
),

amplitude_events_with_account_users as (
    select
        account_user_id,
        account_id,
        null as utm_campaign,
        null as utm_medium,
        null as utm_source,
        null as utm_content,
        null as utm_term,
        null as utm_place,
        event_category,
        event_action,
        event_label,
        null as event_engagement_level,
        event_products_of_interest,
        event_at::timestamp_tz as event_at
    from amplitude_events
),

braze_events_with_account_users as (
    select
        au.account_user_id,
        au.account_id,
        null as utm_campaign,
        null as utm_medium,
        null as utm_source,
        null as utm_content,
        null as utm_term,
        null as utm_place,
        be.event_category,
        be.event_action,
        be.event_label,
        null as event_engagement_level,
        event_products_of_interest,
        be.event_at::timestamp_tz as event_at
    from braze_events as be
        inner join account_users as au
            on be.external_user_id = au.deel_user_id
    where au.has_excluded_email_domain = false -- only include users with accepted email domains
),

all_events_unioned as (
    select * from hubspot_events_with_account_users

    union all

    select * from amplitude_events_with_account_users

    union all

    select * from braze_events_with_account_users
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(
            ['account_user_id', 'event_action', 'event_category', 'event_engagement_level', 'event_label', 'event_at']
        ) }} as unique_key,
        {{ dbt_utils.generate_surrogate_key(
            ['event_action', 'event_category', 'event_engagement_level']
        ) }} as event_unique_key,
        *
    from all_events_unioned
)

select * from final
