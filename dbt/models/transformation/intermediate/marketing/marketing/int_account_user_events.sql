-- int_account_user_events

{{ config(
   materialized = 'incremental',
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
        where session_started_at > (select max(event_at) from {{ this }}) -- noqa
    {% endif %}
),

hubspot_form_submissions as (
    select * from {{ ref('stg_hubspot_deel__contact_form_submissions') }}
    -- only the form submissions with events we are interested
    where form_event_category is not null
    {% if is_incremental() %}
        and form_submitted_at > (select max(event_at) from {{ this }}) -- noqa
    {% endif %}
),

hubspot_lists as (
    select * from {{ ref('stg_hubspot_deel__contact_lists') }}
    -- only the lists with events we are interested
    where contact_list_event_action = 'list_uploaded'
),

hubspot_list_membership as (
    select * from {{ ref('stg_hubspot_deel__contact_list_members') }}
    {% if is_incremental() %}
        where contact_added_at > (select max(event_at) from {{ this }}) -- noqa
    {% endif %}
),

hubspot_zoom_sessions as (
    select * from {{ ref('stg_hubspot_deel__zoom_event_sessions') }}
    {% if is_incremental() %}
        where zoom_session_created_at > (select max(event_at) from {{ this }}) -- noqa
    {% endif %}
),

hubspot_zoom_session_contact as (
    select * from {{ ref('stg_hubspot_deel__zoom_event_session_to_contact') }}
),

hubspot_custom_events as (
    select * from {{ ref('stg_hubspot_deel__custom_events') }}
    where event_action is not null
    {% if is_incremental() %}
        and event_at > (select max(event_at) from {{ this }}) -- noqa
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
     where marketing_team = 'paid'
         and utm_campaign is not null
),

form_submission_events as (
    select
        hubspot_id,
        form_event_category as event_category,
        form_event_action as event_action,
        form_submitted_at as event_at,
        form_title as event_label,
        null as event_engagement_level
    from hubspot_form_submissions
),

list_membership_events as (
    select
        lm.hubspot_id,
        l.contact_list_event_category as event_category,
        l.contact_list_event_action as event_action,
        lm.contact_added_at as event_at,
        l.contact_list_name as event_label,
        null as event_engagement_level
    from hubspot_lists as l
        inner join hubspot_list_membership as lm
            on l.contact_list_id = lm.contact_list_id
),

zoom_events as (
    select
        zsc.hubspot_id,
        zs.zoom_session_type as event_category,
        'event_attended' as event_action,
        zs.zoom_session_created_at as event_at,
        zs.zoom_session_name as event_label,
        null as event_engagement_level
    from hubspot_zoom_sessions as zs
        left join hubspot_zoom_session_contact as zsc
            on zsc.zoom_session_id = zs.zoom_session_id
),

custom_events as (
    select
        hubspot_id,
        event_category,
        event_action,
        event_at,
        page_title as event_label,
        event_engagement_level
    from hubspot_custom_events
),

hubspot_events as (
    select * from form_submission_events

    union all

    select * from list_membership_events

    union all

    select * from zoom_events

    union all

    select * from custom_events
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
             on au.account_user_session_join_key = ae.session_join_key
),

all_events_unioned as (
    select * from hubspot_events_with_account_users

    union all

    select * from amplitude_events_with_account_users
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['account_user_id', 'event_action', 'event_category', 'event_engagement_level', 'event_at']) }} as unique_key,
        {{ dbt_utils.generate_surrogate_key(['event_action', 'event_category', 'event_engagement_level']) }} as event_unique_key,
        *
    from all_events_unioned
)

select * from final
