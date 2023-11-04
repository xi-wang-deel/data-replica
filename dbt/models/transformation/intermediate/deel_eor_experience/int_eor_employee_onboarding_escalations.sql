-- int_eor_employee_onboarding_escalations.sql

{{
  config(
    materialized = 'table',
    unique_key = 'escalation_event_id',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

-- Extract profile events specific to EOR Onboarding escalations and de-escalations (returns)
with profile_events as (

    select
        profile_note_id,
        profile_id,
        eor_contract_id,
        reporter_id,
        reporter_email,
        note_text,
        created_at,
        updated_at,
        profile_note_values[0]['eorEmployeeOnboardingFlowId']::string as onboarding_flow_id,
        profile_note_values[0]['eorEmployeeOnboardingStatusId']::string as onboarding_status_id,
        profile_note_values[0]['userEmail']::string as user_email,
        case
            when note_text like '%Escalated from GSC%' then 'escalation'
            else 'return'
        end as type
    from {{ ref('stg_deel_admin__profile_notes') }}
    where
        profile_note_values[0]['context']::string = 'EOR Employee Onboarding Flow'
        and (
            note_text like '%Escalated from GSC%'
            or note_text like '%Moved to GSC%'
        )

),

escalations as (

    select *
    from profile_events
    where type = 'escalation'

),

returns as (

    select *
    from profile_events
    where type = 'return'

),

-- Get the "leading event", i.e. last log wherein the onboarding flow entered the status in which it was escalated
leading_events as (

    select
        esc.profile_note_id,
        max_by(logs.unique_key, logs.next_status_timestamp) as leading_event_id,
        max(logs.next_status_timestamp) as leading_event_timestamp,
        max_by(logs.event_name, logs.next_status_timestamp) as leading_event_name,
        max_by(logs.next_status, logs.next_status_timestamp) as onboarding_status_name
    from escalations as esc
        left join {{ ref('base_eor_employee_onboarding_logs') }} as logs
            on
                esc.onboarding_flow_id = logs.onboarding_flow_id
                and esc.onboarding_status_id = logs.next_id
    where esc.created_at > logs.next_status_timestamp
    group by 1


),

-- Get the resolution event, i.e. the first log in which the onboarding flow exited the status in which it was escalated
resolutions as (
    select
        esc.profile_note_id,
        min_by(logs.unique_key, logs.next_status_timestamp) as resolution_event_id,
        min(logs.next_status_timestamp) as resolution_timestamp,
        min_by(logs.event_name, logs.next_status_timestamp) as resolution_event_name,
        min_by(logs.next_id, logs.next_status_timestamp) as resolution_next_status_id
    from escalations as esc
        left join {{ ref('base_eor_employee_onboarding_logs') }} as logs
            on
                esc.onboarding_flow_id = logs.onboarding_flow_id
                and esc.onboarding_status_id = logs.previous_id
    where esc.created_at < logs.next_status_timestamp
    group by 1
),

-- Get the de-escalation event, i.e. the first event in which the escalation was returned from HRX to GSC
de_escalations as (
    select
        esc.profile_note_id,
        min_by(ret.profile_note_id, ret.created_at) as return_event_id,
        min_by(ret.reporter_email, ret.created_at) as return_reporter_email,
        min_by(ret.reporter_id, ret.created_at) as return_reporter_id,
        min_by(ret.note_text, ret.created_at) as return_reason,
        min(ret.created_at) as return_timestamp
    from escalations as esc
        left join returns as ret
            on
                esc.onboarding_flow_id = ret.onboarding_flow_id
                and esc.onboarding_status_id = ret.onboarding_status_id
    where esc.created_at < ret.created_at
    group by 1
),

countries as (

    select distinct
        events.onboarding_flow_id,
        contracts.employment_country
    from profile_events as events
        left join {{ ref('base_eor_contracts') }} as contracts
            on events.eor_contract_id = contracts.eor_contract_id

),

final as (

    select

    --primary key
        esc.profile_note_id as escalation_event_id,

        --ids
        esc.onboarding_flow_id,
        esc.onboarding_status_id,
        esc.profile_id,
        esc.reporter_id as escalation_reporter_id,
        leads.leading_event_id,
        res.resolution_event_id,
        res.resolution_next_status_id,
        de_esc.return_event_id,
        de_esc.return_reporter_id,


        --strings
        leads.onboarding_status_name,
        esc.user_email,
        countries.employment_country,
        case
            when de_esc.profile_note_id is not null and res.profile_note_id is not null then 'returned & resolved'
            when de_esc.profile_note_id is not null then 'returned'
            when res.profile_note_id is not null then 'resolved'
            else 'escalated'
        end as escalation_status,
        esc.reporter_email as escalation_reporter_email,
        esc.note_text as escalation_reason,
        leads.leading_event_name,
        res.resolution_event_name,
        de_esc.return_reporter_email,
        de_esc.return_reason,

        --timestamps
        esc.created_at as escalation_timestamp,
        leads.leading_event_timestamp,
        res.resolution_timestamp,
        de_esc.return_timestamp

    from escalations as esc
        left join leading_events as leads
            on esc.profile_note_id = leads.profile_note_id
        left join resolutions as res
            on esc.profile_note_id = res.profile_note_id
        left join de_escalations as de_esc
            on esc.profile_note_id = de_esc.profile_note_id
        left join countries
            on esc.onboarding_flow_id = countries.onboarding_flow_id

)

select *
from final
