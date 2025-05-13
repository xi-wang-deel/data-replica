-- stg_deel_public_stream__hris_termination_details

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as hris_termination_detail_id,

        -- IDs
        termination_impact_id,
        agent_profile_id,
        custom_termination_reason_id,
        public_id,
        hris_termination_reason_id,
        confirmed_timeoff_value_to_be_paid_out,
        offcycle_payroll_event_id,
        contract_id,
        confirmed_vacation_days_to_be_paid_out,
        termination_letter_id,
        hris_profile_id,

        -- Strings
        confirmed_timeoff_unit,
        status,
        personal_email,
        additional_details,
        eligible_for_rehire,
        eligible_for_rehire_reason,
        offcycle_payroll_event_type,
        payroll_type,
        "_meta/op" as meta_op,
        state,
        type,

        -- Numerics
        executed_by,
        confirmed_vacation_days_used,

        -- Booleans
        is_voluntary,
        is_expiration,
        is_auto_approved,

        -- Dates

        -- Timestamps

        -- Semi-structured data


        -- Other
        creation_date,
        desired_end_date,
        effective_from,
        flow_published_at,
        last_date_of_work

    from {{ source('deel_public_stream', 'hris_termination_details_live') }}
    where meta_op != 'd'
)

select *
from final
