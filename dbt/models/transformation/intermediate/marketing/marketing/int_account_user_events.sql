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
    where has_excluded_email_domain = false -- only include users with accepted email domains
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

hubspot_form_submissions as (
    select * from {{ ref('int_hubspot_form_submission_events') }}
    where
        event_action is not null
    {% if is_incremental() %}
        and event_at > dateadd('day', -1, (select max(event_at)::date from {{ this }})) -- noqa
    {% endif %}
),

hubspot_list_memberships as (
    select * from {{ ref('int_hubspot_list_memberships_events') }}
    where
        event_action is not null
    {% if is_incremental() %}
        and event_at > dateadd('day', -1, (select max(event_at)::date from {{ this }})) -- noqa
    {% endif %}
),

-- Deel webinars attendance and registration events
hubspot_deel_webinar_events as (
    select * from {{ ref('int_hubspot_webinar_events') }}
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
hubspot_marketing_events as (
    select * from {{ ref('int_hubspot_marketing_events') }}
    where
        event_action is not null
    {% if is_incremental() %}
        and (created_at > dateadd('day', -1, (select max(event_at)::date from {{ this }})) -- noqa
            or event_at > dateadd('day', -1, (select max(event_at)::date from {{ this }})) -- noqa
            )
    {% endif %}
),

product_tours as (
    select * from {{ ref('stg_hubspot_deel__event_flow_started') }}
    where
        event_flow_name is not null
    {% if is_incremental() %}
        and event_at > dateadd('day', -1, (select max(event_at)::date from {{ this }})) -- noqa
    {% endif %}
),

-- Mapping of events
form_submission_events as (
    select
        hubspot_id,
        event_category,
        event_action,
        event_label,
        null as event_engagement_level,
        products_of_interest as event_products_of_interest,
        event_at
    from hubspot_form_submissions
),

list_membership_events as (
    select
        hubspot_id,
        event_category,
        event_action,
        event_label,
        null as event_engagement_level,
        null as event_products_of_interest,
        event_at
    from hubspot_list_memberships
),

deel_webinar_events as (
    select
        hubspot_id,
        event_category,
        event_action,
        event_label,
        null as event_engagement_level,
        null as event_products_of_interest,
        event_at
    from hubspot_deel_webinar_events
),

marketing_events as (
    select
        hubspot_id,
        event_category,
        event_action,
        event_label,
        event_engagement_level,
        products_of_interest as event_products_of_interest,
        event_at
    from hubspot_marketing_events
),

product_tour_events as (
    select
        hubspot_id,
        'navattic_demo' as event_category,
        'page_clicked' as event_action,
        event_project_name as event_label,
        null as event_engagement_level,
        event_products_of_interest,
        event_at
    from product_tours
),

hubspot_events as (
    select * from form_submission_events

    union all

    select * from list_membership_events

    union all

    select * from deel_webinar_events

    union all

    select * from marketing_events

    union all

    select * from product_tour_events
),

hubspot_events_with_account_users as (
    select
        au.account_user_id,
        au.account_id,
        he.event_category,
        he.event_action,
        he.event_label,
        he.event_engagement_level,
        he.event_products_of_interest,
        he.event_at::timestamp_tz as event_at
    from hubspot_events as he
        inner join account_users as au
            on he.hubspot_id = au.hubspot_id
),

amplitude_events_with_account_users as (
    select
        account_user_id,
        account_id,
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
        be.event_category,
        be.event_action,
        be.event_label,
        null as event_engagement_level,
        event_products_of_interest,
        be.event_at::timestamp_tz as event_at
    from braze_events as be
        inner join account_users as au
            on be.external_user_id = au.deel_user_id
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
