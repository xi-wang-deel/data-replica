-- int_account_user_events

{{ config(
   materialized = 'incremental',
   unique_key = 'unique_key',
   transient = false,
   on_schema_change='append_new_columns',
   schema = 'marketing',
   tags = ['salesforce']
 )
}}

-- Importing CTEs
with account_users as (
    select * from {{ ref('int_account_users') }}
),

marketing_programs as (
    select * from {{ ref('int_marketing_programs') }}
),

amplitude_sessions as (
    select
        session_started_at,
        session_id::varchar || ' | ' || device_id as session_join_key,
        pricing_page_url,
        utm_campaign,
        {{ dbt_utils.generate_surrogate_key(['utm_medium', 'false', 'false']) }} as marketing_program_unique_key
    from {{ ref('int_amplitude_sessions') }}
    {% if is_incremental() %}
        where session_started_at > dateadd('day', -1, (select max(event_at)::date from {{ this }})) -- noqa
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

-- Mapping of events
amplitude_sessions_programs as (
    select
        ams.*,
        coalesce(mp.marketing_team, 'no_marketing_team_attributed') as marketing_team
    from amplitude_sessions as ams
        left join marketing_programs as mp
            on ams.marketing_program_unique_key = mp.unique_key
),

page_view_events as (
    select
        session_join_key,
        'pricing' as event_category,
        'page_viewed' as event_action,
        session_started_at as event_at,
        pricing_page_url as event_label,
        null as event_engagement_level
    from amplitude_sessions_programs
    where pricing_page_url is not null
),

paid_ad_click_events as (
    select
        session_join_key,
        'conversion' as event_category,
        'ad_clicked' as event_action,
        session_started_at as event_at,
        utm_campaign as event_label,
        null as event_engagement_level
    from amplitude_sessions_programs
    where
        marketing_team = 'paid'
        and utm_campaign is not null
),

form_submission_events as (
    select
        hubspot_id,
        event_category,
        event_action,
        event_at,
        event_label,
        null as event_engagement_level
    from hubspot_form_submissions
),

list_membership_events as (
    select
        hubspot_id,
        event_category,
        event_action,
        event_at,
        event_label,
        null as event_engagement_level
    from hubspot_list_memberships
),

deel_webinar_events as (
    select
        hubspot_id,
        event_category,
        event_action,
        event_at,
        event_label,
        null as event_engagement_level
    from hubspot_deel_webinar_events
),

marketing_events as (
    select
        hubspot_id,
        event_category,
        event_action,
        event_at,
        event_label,
        event_engagement_level
    from hubspot_marketing_events
),

hubspot_events as (
    select * from form_submission_events

    union all

    select * from list_membership_events

    union all

    select * from deel_webinar_events

    union all

    select * from marketing_events
),

hubspot_events_with_account_users as (
    select
        au.account_user_id,
        he.event_category,
        he.event_action,
        he.event_at,
        he.event_label,
        he.event_engagement_level
    from hubspot_events as he
        inner join account_users as au
            on he.hubspot_id = au.hubspot_id
),

amplitude_events as (
    select * from page_view_events

    union all

    select * from paid_ad_click_events
),

amplitude_events_with_account_users as (
    select
        au.account_user_id,
        ae.event_category,
        ae.event_action,
        ae.event_at,
        ae.event_label,
        ae.event_engagement_level
    from amplitude_events as ae
        inner join account_users as au
            on ae.session_join_key = au.account_user_session_join_key
),

all_events_unioned as (
    select * from hubspot_events_with_account_users

    union all

    select * from amplitude_events_with_account_users
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['account_user_id', 'event_action', 'event_category', 'event_engagement_level', 'event_at']) }}
            as unique_key,
        {{ dbt_utils.generate_surrogate_key(['event_action', 'event_category', 'event_engagement_level']) }} as event_unique_key,
        *
    from all_events_unioned
)

select * from final
