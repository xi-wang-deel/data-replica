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

revenue as (
    select * from {{ ref('fact_revenues_base') }}
),

revenue_streams as (
    select * from {{ ref('stg_deel_revenue__revenue_streams') }}
),

 -- Extract dates where each account had revenue
revenue_by_date as (
    select
        r.account_id,
        r.revenue_date
    from revenue as r
        inner join revenue_streams as rs
            on r.revenue_stream_id = rs.revenue_stream_id
    where rs.is_saas
    group by 1, 2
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

product_tour_events as (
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
        au.account_id,
        he.event_category,
        he.event_action,
        he.event_at,
        he.event_label,
        he.event_engagement_level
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
        event_at,
        event_label,
        null as event_engagement_level
    from amplitude_events
),

braze_events_with_account_users as (
    select
        au.account_user_id,
        au.account_id,
        be.event_category,
        be.event_action,
        be.event_at,
        be.event_label,
        null as event_engagement_level
    from braze_events as be
        inner join account_users as au
            on be.external_user_id = au.deel_user_id
),

product_tour_events_with_account_users as (
    select
        au.account_user_id,
        au.account_id,
        'navattic_demo' as event_category,
        'page_clicked' as event_action,
        pte.event_at,
        pte.event_project_name as event_label,
        null as event_engagement_level,
    from product_tour_events as pte
        inner join account_users as au
            on pte.hubspot_id = au.hubspot_id
),

all_events_unioned as (
    select * from hubspot_events_with_account_users

    union all

    select * from amplitude_events_with_account_users

    union all

    select * from braze_events_with_account_users

    union all

    select * from product_tour_events_with_account_users
),

with_revenue_date as (
    select
        u.account_user_id,
        u.event_category,
        u.event_action,
        u.event_at,
        u.event_label,
        u.event_engagement_level,
        -- last revenue date before each event
        max(rbd.revenue_date) as max_account_revenue_date
    from all_events_unioned as u
        left join revenue_by_date as rbd
            on u.account_id = rbd.account_id
            and rbd.revenue_date < event_at::date
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(
            ['account_user_id', 'event_action', 'event_category', 'event_engagement_level', 'event_label', 'event_at']
        ) }} as unique_key,
        {{ dbt_utils.generate_surrogate_key(
            ['event_action', 'event_category', 'event_engagement_level']
        ) }} as event_unique_key,
        * exclude (max_account_revenue_date),
        iff(
            datediff('days', max_account_revenue_date, event_at::date) <= 180, 'existing', 'new'
        ) as event_lifecycle_status
    from with_revenue_date
)

select * from final
