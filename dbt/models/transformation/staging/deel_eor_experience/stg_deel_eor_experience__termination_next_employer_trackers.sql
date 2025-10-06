-- stg_deel_eor_experience__termination_next_employer_trackers.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        id as next_employer_tracker_id,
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
        try_to_number(reward_amount::varchar) as reward_amount,

        -- Booleans
        employee_shared_contact as has_employee_shared_contact,

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as updated_at
        -- Semi-structured data

    from
        {{ source('deel_eor_experience_stream', 'termination_next_employer_trackers') }}
    where "_meta/op" != 'd'

)

select *
from final
