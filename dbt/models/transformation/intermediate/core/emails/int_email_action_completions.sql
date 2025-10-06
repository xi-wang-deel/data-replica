-- int_email_action_completions.sql

{{ config(
    materialized = 'table',
    schema = 'platform',
    tags = ['daily', 'emails']
) }}

with emails as (

    select
        email_id,
        last_profile_id::string as last_profile_id,
        email_address,
        lower(event_name) as event_name_lowered,
        email_template_name,
        email_sent_at
    from {{ ref('int_emails') }}
    where
        event_name is not null
        and has_sent = true
        and email_sent_at >= '2024-01-01'

),

event_names as (

    select distinct event_name_lowered
    from emails

),

amplitude_events as (

    select
        events.event_uuid,
        events.profile_id::string as profile_id,
        lower(events.event_type) as event_name_lowered,
        events.event_at
    from {{ ref('int_amplitude_events') }} as events
        inner join event_names
            on
                lower(events.event_type) = event_names.event_name_lowered
                and events.event_at >= '2024-01-01'
                and events.is_deel_internal is distinct from true  -- exclude internal users

),

final as (

    select
        emails.email_id,
        emails.event_name_lowered as event_name,
        count_if(amplitude_events.event_at between emails.email_sent_at and dateadd(minute, 60, emails.email_sent_at)
        ) > 0 as has_action_completed_60_mins,
        min(amplitude_events.event_at) as action_completed_at  -- first event per matching email
    from emails
        inner join amplitude_events
            on
                emails.last_profile_id = amplitude_events.profile_id
                and emails.event_name_lowered = amplitude_events.event_name_lowered
                and emails.email_sent_at <= amplitude_events.event_at -- ensure event occurred after email was sent
    group by 1, 2

)

select *
from final
