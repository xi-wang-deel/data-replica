-- int_amplitude_account_user_events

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
    where marketing_team = 'paid'
),

amplitude_events as (
    select
        user_id,
        event_at,
        account_user_event_category as event_category,
        account_user_event_action as event_action,
        page_url as event_label
    from {{ ref('int_amplitude_events') }}
    where user_id is not null
        and account_user_event_category is not null
    {% if is_incremental() %}
        and event_at > dateadd('day', -1, (select max(event_at)::date from {{ this }})) -- noqa
    {% endif %}
    group by all
),

-- Use amplitude_sessions for ad click event as it is cleaner for UTMs
amplitude_sessions as (
    select
        session_started_at as event_at,
        session_id::varchar || ' | ' || device_id as session_join_key,
        utm_campaign as event_label,
         {{ dbt_utils.generate_surrogate_key(['utm_medium', 'false', 'false']) }} as marketing_program_unique_key
    from {{ ref('int_amplitude_sessions') }}
    where
        utm_campaign is not null
    {% if is_incremental() %}
        and session_started_at > dateadd('day', -1, (select max(event_at)::date from {{ this }})) -- noqa
    {% endif %}
),

-- Mapping of events
page_events as (
    select
        au.account_user_id,
        au.account_id,
        ae.event_category,
        ae.event_action,   
        ae.event_at,
        ae.event_label
    from amplitude_events as ae
        inner join account_users as au
            on ae.user_id = au.deel_user_id
),

paid_ad_click_events as (
    select
        au.account_user_id,
        au.account_id,
        'conversion' as event_category,
        'ad_clicked' as event_action,
        ams.event_at,
        ams.event_label
    from amplitude_sessions as ams
        inner join marketing_programs as mp
            on ams.marketing_program_unique_key = mp.unique_key
        inner join account_users as au
            on ams.session_join_key = au.account_user_session_join_key
),

all_events_unioned as (
    select * from page_events

    union all

    select * from paid_ad_click_events
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(
            ['account_user_id', 'event_action', 'event_category', 'event_label', 'event_at']
        ) }} as unique_key,
        *
    from all_events_unioned
)

select * from final
