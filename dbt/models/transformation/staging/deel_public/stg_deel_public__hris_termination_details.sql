-- stg_deel_public__hris_termination_details

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as termination_id,

        --removing hris as it seems that the data is both HRIS and GP
        hris_profile_id as profile_id,
        hris_termination_reason_id as termination_reason_id,
        termination_impact_id,
        termination_letter_id,
        custom_termination_reason_id,
        responsibility_assignee,
        executed_by,
        contract_id,
        agent_profile_id,

        -- Strings
        additional_details,
        status,
        type,
        state,
        payroll_type,
        eligible_for_rehire_reason,
        eligible_for_rehire as eligible_for_rehire_raw,
        confirmed_timeoff_unit,

        -- Numerics
        confirmed_vacation_days_used,
        confirmed_vacation_days_to_be_paid_out,
        confirmed_timeoff_value_to_be_paid_out,

        -- Booleans
        is_voluntary,
        confirmed_client_notification,
        coalesce(eligible_for_rehire = 'YES', false) as is_eligible_for_rehire,
        is_auto_approved,

        -- Dates

        -- Timestamps
        effective_from,
        creation_date as created_at,
        _fivetran_synced as updated_at,
        last_date_of_work,
        desired_end_date,
        end_date

        -- Semi-structured data

    from {{ source('deel_public', 'hris_termination_details') }}
    where _fivetran_deleted = false
)

select *
from final
