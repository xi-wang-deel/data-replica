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

{% set utm_params = ['utm_source', 'utm_medium', 'utm_campaign', 'utm_content', 'utm_term', 'utm_place'] %}

with events as (
    select
        {{ dbt_utils.generate_surrogate_key(['session_id', 'device_id']) }} as session_device_key,
        *
    from {{ ref('stg_amplitude__events') }}
    where
        -- Filter out dirty events from the future, so that they don't throw off max(session_date) in the next step
        event_at::date <= current_date
    {% if is_incremental() %} --noqa
        and event_at >= (select max(session_date)::date from {{ this }}) - interval '1 day' --noqa
    {% endif %} --noqa
),

-- Get the UTMs for the first event of each session-device where neither source nor medium is null
utm_events as (
    select
        session_device_key,
        min_by(event_uuid, event_at) as event_uuid,
        {% for utm_param in utm_params %}
        min_by({{ utm_param }}, event_at) as {{ utm_param }} {% if not loop.last %}, {% endif %}
        {% endfor %}
    from events
    where
        utm_medium is not null
        and utm_source is not null
    group by 1
),

-- Use UTMs based on the first event with UTMs; take other values from the first event (e.g. profile_ids can change across a session)
sessions as (
    select
        events.session_id,
        events.device_id,
        events.event_at::date as session_date,
        /* there are records exactly at the same time which makes ordering becomes arbitrary
           “penalize” records with a null in the ordering expression so when two has the same event_at, the non-null one wins
        */
        min_by(events.contractor_profile_uuid, dateadd('nanosecond', iff(events.contractor_profile_uuid is null, 1, 0), event_at)) as contractor_profile_uuid,
        min_by(events.client_profile_uuid, dateadd('nanosecond', iff(events.client_profile_uuid is null, 1, 0), event_at)) as client_profile_uuid,
        min_by(events.user_uuid, dateadd('nanosecond', iff(events.user_uuid is null, 1, 0), event_at)) as user_uuid,
        min_by(events.account_type, dateadd('nanosecond', iff(events.account_type is null, 1, 0), event_at)) as account_type,
        {% for utm_param in utm_params %}
        max(utm_events.{{ utm_param }}) as {{ utm_param }},
        {% endfor %}
        max(events.referrer) as referrer,
        min(events.event_at) as session_started_at,
        max(events.event_at) as session_completed_at
    from events
        left join utm_events
            on events.event_uuid = utm_events.event_uuid
    group by all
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
