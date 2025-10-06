-- eor_termination_next_employer_trackers.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ['hourly', 'eor']
) }}

with final as (

    select
        -- IDs
        next_employer_tracker_id,
        eor_contract_id,
        referral_invitation_id,

        -- strings
        organization_name,
        organization_website,
        next_contact_name,
        next_contact_email,
        reward_method,
        status,
        feedback_rating,
        feedback_comment,
        reason_for_leaving,
        employee_personal_email,

        -- numerics
        reward_amount,

        -- Booleans
        has_employee_shared_contact,

        -- Dates

        -- Timestamps
        updated_at

        -- Semi-structured data

    from {{ ref('stg_deel_eor_experience__termination_next_employer_trackers') }}
)

select *
from final
