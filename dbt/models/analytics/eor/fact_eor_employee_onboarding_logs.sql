{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"],
    persist_docs = {'relation': true, 'columns': true}
) }}

-- For logs with escalations, get the first escalation event ID for easier joining with eor_employee_onboarding_escalations.
-- The first event is obtained because back-and-forth escalations & de-escalations can occur in a single status.
with onboarding_escalations as (

    select
        resolution_event_id,

        -- Event ID of status' first escalation
        min_by(escalation_event_id, escalation_timestamp) as first_escalation_event_id,

        -- Escalation reporter email of status' first escalation
        min_by(escalation_reporter_email, escalation_timestamp) as first_escalation_reporter_email,

        -- Timestamp of status' first escalation
        min(escalation_timestamp) as first_escalation_timestamp,

        -- Return timestamp of status' last escalation
        max_by(return_timestamp, escalation_timestamp) as last_return_timestamp,

        -- Total amount of time that the status was actually escalated
        sum(
            datediff(
                'minute', escalation_timestamp,
                least(
                    coalesce(return_timestamp, current_timestamp()),
                    coalesce(resolution_timestamp, current_timestamp())
                )
            )
        ) as duration_escalated_in_minutes
    from {{ ref('int_eor_employee_onboarding_escalations') }}
    group by 1

),

final as (

    select

        -- Primary Key
        logs.unique_key,

        -- IDs
        logs.onboarding_flow_id,
        logs.previous_id,
        logs.next_id,
        logs.actioner_user_id,
        esc.first_escalation_event_id,

        -- Strings
        logs.previous_status,
        logs.next_status,
        logs.actioner_email,
        logs.event_name,
        logs.hrx_actionable_event_name,
        logs.profile_events_category,
        logs.onboarding_checklist_category,
        esc.first_escalation_reporter_email,

        -- Numerics
        logs.duration_in_minutes,
        logs.duration_in_hours,
        esc.duration_escalated_in_minutes,

        -- Booleans
        logs.is_most_recent_event_type,
        coalesce(esc.resolution_event_id is not null, false) as has_escalation,

        -- Timestamps
        logs.previous_status_timestamp,
        logs.next_status_timestamp,
        esc.first_escalation_timestamp,
        esc.last_return_timestamp

    from
        {{ ref('base_eor_employee_onboarding_logs') }} as logs
        left join
            onboarding_escalations as esc
            on
                logs.unique_key = esc.resolution_event_id

)

select *
from final
