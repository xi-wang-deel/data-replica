-- int_email_action_completions.sql

{{ config(
    materialized = 'table',
    schema = 'platform',
    tags = ['daily', 'emails']
) }}

with emails as (

    select
        email_id,
        last_profile_id,
        email_address,
        event_name,
        email_template_name,
        email_sent_at
    from {{ ref('int_emails') }}
    where
        event_name is not null
        and has_sent = true
        and email_sent_at >= '2024-01-01'

),

event_names as (

    select distinct event_name as event_type
    from emails

),

amplitude_events as (

    select
        events.event_uuid,
        events.profile_id::string as profile_id,
        events.event_type,
        events.event_at
    from {{ ref('int_amplitude_events') }} as events
        inner join event_names
            on
                events.event_type = event_names.event_type
                and events.event_at >= '2024-01-01'
                and events.is_deel_internal is distinct from true  -- exclude internal users

),

final as (

    select
        emails.email_id,
        emails.event_name,
        true as has_action_completed,
        min(amplitude_events.event_at) as action_completed_at  -- first event per matching email
    from emails
        inner join amplitude_events
            on
                emails.last_profile_id = amplitude_events.profile_id
                and emails.event_name = amplitude_events.event_type
                and amplitude_events.event_at between emails.email_sent_at and dateadd(minute, 60, emails.email_sent_at) -- 60 min window after email sent
    group by 1, 2

)

select *
from final
