-- eor_employee_onboarding_escalations.sql

{{
  config(
    materialized = 'table',
    unique_key = 'escalation_event_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_eor_experience',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
  )
}}

with final as (

    select

    --primary key
        escalation_event_id,

        --ids
        onboarding_flow_id,
        onboarding_status_id,
        profile_id,
        escalation_reporter_id,
        leading_event_id,
        resolution_event_id,
        resolution_next_status_id,
        return_event_id,
        return_reporter_id,


        --strings
        onboarding_status_name,
        user_email,
        employment_country,
        escalation_status,
        escalation_reporter_email,
        escalation_reason,
        leading_event_name,
        resolution_event_name,
        return_reporter_email,
        return_reason,

        --timestamps
        escalation_timestamp,
        leading_event_timestamp,
        resolution_timestamp,
        return_timestamp

    from {{ ref('int_eor_employee_onboarding_escalations') }}

)

select *
from final
