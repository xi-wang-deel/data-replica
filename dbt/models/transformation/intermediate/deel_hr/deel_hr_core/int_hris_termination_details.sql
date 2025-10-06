-- int_hris_termination_details

{{
  config(
    materialized = 'table',
    unique_key = 'termination_id',
    schema = 'deel_hr',
    tags = ['hourly']
  )
}}

with time_to_submit_termination_request as (
    select
        termination_details_id,
        minutes_in_step as minutes_to_submit_termination_request
    from {{ ref('int_hris_termination_step_duration') }}
    where
        action in ('CREATED_FROM_INTEGRATION')
        and is_current_step = false
),

total_processing_time as (
    select
        termination_details_id,
        sum(minutes_in_step) as total_processing_minutes
    from {{ ref('int_hris_termination_step_duration') }}
    group by 1
),

client_confirmation_datetime as (
    select distinct
        termination_details_id,
        created_at as client_confirmed_at
    from {{ ref('int_hris_termination_step_duration') }}
    where action = 'CLIENT_CONFIRMED'
),

prm_confirmation_datetime as (
    select
        termination_details_id,
        min(created_at) as prm_confirmed_at
    from {{ ref('int_hris_termination_step_duration') }}
    where action = 'MOVED_TO_CONFIRMED'
    group by all
),

termination_mass_edited as (
    select
        termination_details_id,
        created_at
    from {{ ref('int_hris_termination_step_duration') }}
    where action = 'ADMIN_MASS_EDIT'
    qualify row_number() over (partition by termination_details_id order by created_at) = 1
),

prm as (
    select
        termination_details_id,
        icp_profile_id
    from {{ ref('stg_deel_public__hris_termination_requests_prms') }}
    qualify row_number() over (partition by termination_details_id order by updated_at desc) = 1
),

severance as (
    select
        termination_details_id,
        state as severance_state,
        type as severance_type,
        time_unit as severance_time_unit,
        amount as severance_amount,
        currency as severance_currency
    from {{ ref('stg_deel_public__hris_termination_severance_requests') }}
    qualify row_number() over (partition by termination_details_id order by updated_at desc) = 1
),

final as (
    select
        -- IDs
        t.termination_id,
        t.profile_id,
        t.termination_reason_id,
        t.termination_impact_id,
        t.responsibility_assignee,
        t.executed_by,
        t.contract_id,
        t.agent_profile_id,
        prm.icp_profile_id,
        t.custom_termination_reason_id,

        -- Strings
        t.additional_details,
        t.status,
        t.type,
        t.state,
        t.payroll_type,
        htr.termination_reason,
        tsr.severance_state,
        tsr.severance_type,
        tsr.severance_time_unit,
        tsr.severance_amount,
        tsr.severance_currency,
        t.eligible_for_rehire_reason,
        t.confirmed_timeoff_unit,

        -- Numerics
        t.confirmed_vacation_days_used,
        t.confirmed_vacation_days_to_be_paid_out,
        tpt.total_processing_minutes,
        tstr.minutes_to_submit_termination_request,
        t.confirmed_timeoff_value_to_be_paid_out,

        -- Booleans
        t.is_voluntary,
        t.confirmed_client_notification,
        htc.is_termination_marked_open,
        htc.is_vacation_days_confirmed_with_client,
        htc.is_severance_confirmed_with_icp,
        htc.is_end_date_confirmed_with_client,
        t.is_eligible_for_rehire,
        t.is_auto_approved,
        iff(tme.termination_details_id is not null, true, false) as is_admin_mass_edited,

        -- Dates

        -- Timestamps
        t.effective_from,
        t.created_at,
        t.updated_at,
        t.last_date_of_work,
        t.end_date,
        t.desired_end_date,
        ccd.client_confirmed_at,
        pcd.prm_confirmed_at,
        tme.created_at as admin_mass_edited_at

        -- Semi-structured data

    from
        {{ ref('stg_deel_public__hris_termination_details') }} as t
        left join {{ ref('stg_deel_public__hris_termination_checks') }} as htc
            on t.termination_id = htc.termination_details_id
        left join prm
            on t.termination_id = prm.termination_details_id
        left join total_processing_time as tpt
            on t.termination_id = tpt.termination_details_id
        left join severance as tsr
            on t.termination_id = tsr.termination_details_id
        left join {{ ref('stg_deel_public__hris_termination_reasons') }} as htr
            on t.termination_reason_id = htr.termination_reason_id
        left join time_to_submit_termination_request as tstr
            on t.termination_id = tstr.termination_details_id
        left join client_confirmation_datetime as ccd
            on t.termination_id = ccd.termination_details_id
        left join prm_confirmation_datetime as pcd
            on t.termination_id = pcd.termination_details_id
        left join termination_mass_edited as tme
            on t.termination_id = tme.termination_details_id
)

select *
from final
