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
    where event_at >= dateadd('day',
                                -1,
                                (select max(session_date)::date from {{ this }})
                                )
    {% endif %}
),

with_first_utms as (
    select
        session_id,
        device_id,
        first_value(contractor_profile_id) over (partition by session_id, event_at::date
                                      order by event_at) as contractor_profile_id,
        first_value(client_profile_id) over (partition by session_id, event_at::date
                                      order by event_at) as client_profile_id,
        first_value(user_id) over (partition by session_id, event_at::date
                                      order by event_at) as user_id,
        first_value(utm_source) over (partition by session_id, event_at::date
                                      order by event_at) as utm_source,
        first_value(utm_medium) over (partition by session_id, event_at::date
                                      order by event_at) as utm_medium,
        first_value(utm_campaign) over (partition by session_id, event_at::date
                                      order by event_at) as utm_campaign,
        first_value(utm_content) over (partition by session_id, event_at::date
                                      order by event_at) as utm_content,
        first_value(utm_term) over (partition by session_id, event_at::date
                                      order by event_at) as utm_term,
        first_value(account_type) over (partition by session_id, event_at::date
                                      order by event_at) as account_type,
        event_at::date as session_date,
        event_at
    from events
),

sessions as (
    select
        session_id,
        device_id,
        contractor_profile_id,
        client_profile_id,
        user_id,
        utm_source,
        utm_medium,
        utm_campaign,
        utm_content,
        utm_term,
        account_type,
        session_date,
        min(event_at) as session_started_at,
        max(event_at) as session_completed_at
    from with_first_utms
    {{ dbt_utils.group_by(n=12) }}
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
