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
with amplitude_events as (
    select * from {{ ref('int_amplitude_account_user_events') }}
    where
        event_action is not null
    {% if is_incremental() %}
        and last_modified_at > dateadd('day', -1, (select max(event_at)::date from {{ this }})) -- noqa
    {% endif %}
),

braze_events as (
    select * from {{ ref('int_braze_account_user_events') }}
    where
        event_action is not null
    {% if is_incremental() %}
        and last_modified_at > dateadd('day', -1, (select max(event_at)::date from {{ this }})) -- noqa
    {% endif %}
),

hubspot_events as (
    select * from {{ ref('int_hubspot_touchpoints') }}
    where
        event_action is not null
    {% if is_incremental() %}
        and last_modified_at > dateadd('day', -1, (select max(event_at)::date from {{ this }} )) -- noqa1
    {% endif %}
),

hubspot_events_with_account_users as (
    select
        unique_key,
        account_user_id,
        utm_campaign,
        utm_medium,
        utm_source,
        utm_content,
        utm_term,
        utm_place,
        event_category,
        event_action,
        event_label,
        event_engagement_level,
        event_override_attribute,
        event_host,
        event_asset,
        products_of_interest as event_products_of_interest,
        event_at::timestamp_tz as event_at,
        created_at::timestamp_tz as event_list_uploaded_at,
        event_date,
        last_modified_at
    from hubspot_events
),

amplitude_events_with_account_users as (
    select
        unique_key,
        account_user_id,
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
        event_override_attribute,
        event_host,
        event_asset,
        event_products_of_interest,
        event_at::timestamp_tz as event_at,
        null as event_list_uploaded_at,
        event_date,
        last_modified_at
    from amplitude_events
),

braze_events_with_account_users as (
    select
        unique_key,
        account_user_id,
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
        event_override_attribute,
        event_host,
        event_asset,
        event_products_of_interest,
        event_at::timestamp_tz as event_at,
        null as event_list_uploaded_at,
        event_date,
        last_modified_at
    from braze_events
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
            ['event_action', 'event_category', 'event_override_attribute']
        ) }} as event_override_key,
        *
    from all_events_unioned
)

select * from final
