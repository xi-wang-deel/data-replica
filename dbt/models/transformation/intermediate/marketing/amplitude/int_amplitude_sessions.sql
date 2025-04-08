-- int_amplitude_sessions

{{ config(
    schema = 'marketing',
    materialized = 'incremental',
    transient = false,
    unique_key = 'session_date_id',
    tags = ['salesforce'],
    on_schema_change = 'sync_all_columns',
    snowflake_warehouse = 'TRANSFORMING_S'
) }}

with events as (
    select
        * exclude (utm_medium, utm_source),
        coalesce(utm_medium, organic_medium) as utm_medium,
        coalesce(utm_source, organic_source) as utm_source
    from {{ ref('stg_amplitude__events') }}
    where
        -- Filter out dirty events from the future, so that they don't throw off max(session_date) in the next step
        event_at::date <= current_date
    {% if is_incremental() %} --noqa
        -- TEMP WILL REVERSE AFTER RUNNING THE TABLE
        and event_at >= (select max(session_date)::date from {{ this }}) - interval '15 day' --noqa
    {% endif %} --noqa
),

-- Get the UTMs for the first event of each session where neither source nor medium is null
utm_events as (
    select
        session_id,
        device_id,
        event_uuid,
        utm_source,
        utm_medium,
        utm_campaign,
        utm_content,
        utm_term,
        utm_place
    from events
    where
        utm_medium is not null
        and utm_source is not null
    qualify row_number() over (
        partition by session_id, device_id
        order by event_at
    ) = 1
),

-- Use UTMs based on the first event with UTMs; take other values from the first event (e.g. profile_ids can change
-- across a session)
with_first_utms as (
    select
        events.session_id,
        events.device_id,
        first_value(events.contractor_profile_uuid) over (
            partition by events.session_id, events.device_id, events.event_at::date
            order by events.event_at
        ) as contractor_profile_uuid,
        first_value(events.client_profile_uuid) over (
            partition by events.session_id, events.device_id, events.event_at::date
            order by events.event_at
        ) as client_profile_uuid,
        first_value(events.user_uuid) over (
            partition by events.session_id, events.device_id, events.event_at::date
            order by events.event_at
        ) as user_uuid,
        first_value(events.account_type) over (
            partition by events.session_id, events.device_id, events.event_at::date
            order by events.event_at
        ) as account_type,
        lower(utm_events.utm_source) as utm_source,
        lower(utm_events.utm_medium) as utm_medium,
        lower(utm_events.utm_campaign) as utm_campaign,
        lower(utm_events.utm_content) as utm_content,
        lower(utm_events.utm_term) as utm_term,
        lower(utm_events.utm_place) as utm_place,
        events.referrer,
        events.page_url,
        events.event_at::date as session_date,
        events.event_at
    from
        events
        left join utm_events
            on events.event_uuid = utm_events.event_uuid
),

sessions as (
    select
        session_id,
        device_id,
        session_date,
        contractor_profile_uuid,
        client_profile_uuid,
        user_uuid,
        account_type,
        min(iff(
            page_url like '%/pricing%',
            page_url,
            null
        )) as pricing_page_url,
        max(utm_source) as utm_source,
        max(utm_medium) as utm_medium,
        max(utm_campaign) as utm_campaign,
        max(utm_content) as utm_content,
        max(utm_term) as utm_term,
        max(utm_place) as utm_place,
        max(referrer) as referrer,
        min(event_at) as session_started_at,
        max(event_at) as session_completed_at
    from with_first_utms
    {{ dbt_utils.group_by(n=7) }} -- noqa
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(
            ['session_date', 'device_id', 'session_id']
        ) }} as session_date_id,
        *
    from sessions
)

select * from final
