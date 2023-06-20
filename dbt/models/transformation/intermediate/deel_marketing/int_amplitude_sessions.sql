-- int_amplitude_sessions.sql

{{ config(
    schema = 'marketing',
    materialized = 'incremental',
    unique_key = 'session_date_id',
    tags = ['salesforce']
) }}

with events as (
    select *
    from {{ ref('stg_amplitude__events') }}
    {% if is_incremental() %}
    where event_time >= dateadd('day',
                                -1,
                                (select max(session_date)::date from {{ this }})
                                )
    {% endif %}
),

with_first_utms as (
    select
        session_id,
        device_id,
        first_value(profile_id) over (partition by session_id, event_time::date
                                      order by event_time) as profile_id,
        first_value(user_id) over (partition by session_id, event_time::date
                                      order by event_time) as user_id,
        first_value(account_id) over (partition by session_id, event_time::date
                                      order by event_time) as account_id,
        first_value(utm_source) over (partition by session_id, event_time::date
                                      order by event_time) as utm_source,
        first_value(utm_medium) over (partition by session_id, event_time::date
                                      order by event_time) as utm_medium,
        first_value(utm_campaign) over (partition by session_id, event_time::date
                                      order by event_time) as utm_campaign,
        first_value(utm_content) over (partition by session_id, event_time::date
                                      order by event_time) as utm_content,
        first_value(utm_term) over (partition by session_id, event_time::date
                                      order by event_time) as utm_term,
        event_time::date as session_date,
        event_time
    from events
),

sessions as (
    select
        session_id,
        device_id,
        profile_id,
        user_id,
        account_id,
        utm_source,
        utm_medium,
        utm_campaign,
        utm_content,
        utm_term,
        session_date,
        min(event_time) as session_started_at,
        max(event_time) as session_completed_at
    from with_first_utms
    {{ dbt_utils.group_by(n=11) }}
),

final as (
    select
        {{ dbt_utils.surrogate_key(['session_date',
                                    'device_id',
                                    'session_id']
                                  ) }} as session_date_id,
        *
    from sessions
)

select * from final
