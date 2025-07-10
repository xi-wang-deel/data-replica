-- int_contract_terminations.sql

{{
  config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
  )
}}

with

contracts as (

    select *
    from {{ ref('stg_deel_public__contract') }}

),

ic_eor_and_peo as (

    select
        t.contract_termination_id as termination_id,
        t.termination_reason_id,
        t.termination_impact_id,
        t.contract_id,
        'ic' as contract_type_main,
        t.termination_reason,
        t.termination_type,
        t.description as termination_description,
        c.status in ('completed', 'cancelled', 'user_cancelled') and c.completed_at::date <= current_date as is_termination_executed,
        t.is_addressable as is_termination_addressable,
        t.created_at as termination_created_at,
        t.updated_at as termination_updated_at,
        c.completed_at::date as termination_end_date,
        c.completion_date::date as termination_desired_end_date,
        t.initiated_by_profile_id as ic_termination_initiated_by_profile_id,
        t.termination_letter_id as ic_termination_letter_id,
        t.termination_letter_file_id as ic_termination_letter_file_id,
        t.frequency as ic_termination_frequency,
        t.initiated_by_side as ic_termination_initiated_by_side,
        t.cancel_signature_reason as ic_termination_cancel_signature_reason,
        t.signature_requirement_type as ic_termination_signature_requirement_type,
        t.is_termination_letter_signed as ic_is_termination_letter_signed,
        t.termination_letter_client_signed_at as ic_termination_letter_client_signed_at,
        t.termination_letter_worker_signed_at as ic_termination_letter_worker_signed_at,
        t.termination_letter_signed_at as ic_termination_letter_signed_at,
        t.termination_letter_created_at as ic_termination_letter_created_at,
        t.custom_termination_reason_id,
        try_cast(t.is_eligible_for_rehire as boolean) as is_eligible_for_rehire

    from {{ ref('int_ic_contract_terminations') }} as t
        left join contracts as c
            on t.contract_id = c.contract_id

    union all

    select
        t.termination_id,
        null as termination_reason_id,
        t.termination_impact_id,
        t.contract_id,
        'eor' as contract_type_main,
        initcap(replace(t.request_step__reason, '_', ' ')) as termination_reason,
        t.type as termination_type,
        t.request_step__reason_detail as termination_description,
        c.status in ('completed', 'cancelled', 'user_cancelled')
        and (t.status = 'COMPLETED' or c.completed_at::date <= current_date) as is_termination_executed,
        t.is_addressable as is_termination_addressable,
        t.created_at as termination_created_at,
        t.updated_at as termination_updated_at,
        coalesce(t.end_date::date, iff(is_termination_executed = true, c.completed_at::date, null)) as termination_end_date,
        t.desired_end_date::date as termination_desired_end_date,

        null as ic_termination_initiated_by_profile_id,
        null as ic_termination_letter_id,
        null as ic_termination_letter_file_id,
        null as ic_termination_frequency,
        null as ic_termination_initiated_by_side,
        null as ic_termination_cancel_signature_reason,
        null as ic_termination_signature_requirement_type,
        null as ic_is_termination_letter_signed,
        null as ic_termination_letter_client_signed_at,
        null as ic_termination_letter_worker_signed_at,
        null as ic_termination_letter_signed_at,
        null as ic_termination_letter_created_at,
        t.custom_termination_reason_id,
        try_cast(t.is_eligible_for_rehire as boolean) as is_eligible_for_rehire

    from {{ ref('int_eor_termination_flows') }} as t
        inner join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on t.eor_contract_id = ec.eor_contract_id
        inner join contracts as c
            on ec.contract_id = c.contract_id
    where t.status != 'CANCELLED'

    union all

    select
        t.peo_employee_termination_id as termination_id,
        htr.termination_reason_id,
        t.termination_impact_id,
        peo.deel_contract_id as contract_id,
        'peo' as contract_type_main,
        htr.termination_reason,
        t.type as termination_type,
        t.reason as termination_description,
        c.status in ('completed', 'cancelled', 'user_cancelled') and t.status = 'EXECUTED' as is_termination_executed,
        null as is_termination_addressable,
        t.created_at as termination_created_at,
        t.updated_at as termination_updated_at,
        coalesce(peo.deactivated_at::date, c.completed_at::date) as termination_end_date,
        t.desired_contract_end_date::date as termination_desired_end_date,

        null as ic_termination_initiated_by_profile_id,
        null as ic_termination_letter_id,
        null as ic_termination_letter_file_id,
        null as ic_termination_frequency,
        null as ic_termination_initiated_by_side,
        null as ic_termination_cancel_signature_reason,
        null as ic_termination_signature_requirement_type,
        null as ic_is_termination_letter_signed,
        null as ic_termination_letter_client_signed_at,
        null as ic_termination_letter_worker_signed_at,
        null as ic_termination_letter_signed_at,
        null as ic_termination_letter_created_at,
        null as custom_termination_reason_id,
        null as is_eligible_for_rehire

    from {{ ref('stg_deel_peo__peo_employee_terminations') }} as t
        inner join {{ ref('stg_deel_peo__peo_contracts') }} as peo
            on t.peo_contract_id = peo.id
        left join contracts as c
            on peo.deel_contract_id = c.contract_id
        left join {{ ref('stg_deel_public__hris_termination_reasons') }} as htr
            on
                t.deel_termination_reason_id = htr.termination_reason_public_id
                and htr.is_peo = true

),

hris_generic as (

    select
        t.*,
        c.status in ('completed', 'cancelled', 'user_cancelled') and t.status = 'EXECUTED' as is_termination_executed,
        c.contract_type_main,
        -- Assign numeric values to each status for the purpose of ordering
        case
            when t.status = 'EXECUTED' then 0
            when t.status = 'PENDING' then 1
            when t.status = 'REQUESTED' then 2
            when t.status = 'CANCELED' then 3
            else 4
        end as status_custom_order
    from {{ ref('int_hris_termination_details') }} as t
        inner join contracts as c
            on t.contract_id = c.contract_id
    qualify row_number() over (partition by t.contract_id order by status_custom_order) = 1

),

all_contracts as (

    select
        -- Fields to Coalesce
        coalesce(iep.termination_id, hris.termination_id) as termination_id,
        coalesce(iep.termination_reason_id, hris.termination_reason_id) as termination_reason_id,
        coalesce(iep.termination_impact_id, hris.termination_impact_id) as termination_impact_id,
        coalesce(iep.contract_id, hris.contract_id) as contract_id,
        coalesce(iep.custom_termination_reason_id, hris.custom_termination_reason_id) as custom_termination_reason_id,
        coalesce(iep.contract_type_main, hris.contract_type_main) as contract_type_main,
        coalesce(iep.termination_reason, hris.termination_reason) as termination_reason,
        coalesce(iep.termination_type, hris.type) as termination_type,
        coalesce(iep.termination_created_at, hris.created_at) as termination_created_at,
        coalesce(iep.termination_updated_at, hris.updated_at) as termination_updated_at,
        coalesce(iep.termination_end_date, hris.effective_from, hris.end_date) as termination_end_date,
        coalesce(iep.termination_desired_end_date, hris.desired_end_date) as termination_desired_end_date,
        coalesce(iep.is_termination_executed, hris.is_termination_executed, false) as is_termination_executed,
        coalesce(iep.is_eligible_for_rehire, hris.is_eligible_for_rehire) as is_eligible_for_rehire,

        -- IC/EOR/PEO Specific Fields
        iep.termination_description,
        iep.is_termination_addressable,
        iep.ic_termination_initiated_by_profile_id,
        iep.ic_termination_letter_id,
        iep.ic_termination_letter_file_id,
        iep.ic_termination_frequency,
        iep.ic_termination_initiated_by_side,
        iep.ic_termination_cancel_signature_reason,
        iep.ic_termination_signature_requirement_type,
        iep.ic_is_termination_letter_signed,
        iep.ic_termination_letter_client_signed_at,
        iep.ic_termination_letter_worker_signed_at,
        iep.ic_termination_letter_signed_at,
        iep.ic_termination_letter_created_at,

        -- HRIS Termination-specific Fields
        hris.last_date_of_work as hris_termination_last_date_of_work,
        hris.status as hris_termination_status,
        hris.client_confirmed_at as hris_termination_client_confirmed_at,
        hris.profile_id as hris_termination_profile_id,
        hris.responsibility_assignee as hris_termination_responsibility_assignee,
        hris.executed_by as hris_termination_executed_by,
        hris.agent_profile_id as hris_termination_agent_profile_id,
        hris.icp_profile_id as hris_termination_icp_profile_id,
        hris.additional_details as hris_termination_additional_details,
        hris.state as hris_termination_state,
        hris.payroll_type as hris_termination_payroll_type,
        hris.severance_state as hris_termination_severance_state,
        hris.severance_type as hris_termination_severance_type,
        hris.severance_time_unit as hris_termination_severance_time_unit,
        hris.severance_amount as hris_termination_severance_amount,
        hris.severance_currency as hris_termination_severance_currency,
        hris.confirmed_vacation_days_used as hris_termination_confirmed_vacation_days_used,
        hris.confirmed_vacation_days_to_be_paid_out as hris_termination_confirmed_vacation_days_to_be_paid_out,
        hris.total_processing_minutes as hris_termination_total_processing_minutes,
        hris.minutes_to_submit_termination_request as hris_termination_minutes_to_submit_termination_request,
        hris.is_voluntary as hris_termination_is_voluntary,
        hris.confirmed_client_notification as hris_termination_confirmed_client_notification,
        hris.is_termination_marked_open as hris_termination_is_termination_marked_open,
        hris.is_vacation_days_confirmed_with_client as hris_termination_is_vacation_days_confirmed_with_client,
        hris.is_severance_confirmed_with_icp as hris_termination_is_severance_confirmed_with_icp,
        hris.is_end_date_confirmed_with_client as hris_termination_is_end_date_confirmed_with_client,
        hris.prm_confirmed_at as hris_termination_prm_confirmed_at,
        hris.eligible_for_rehire_reason as hris_eligible_for_rehire_reason,
        hris.is_eligible_for_rehire as hris_is_eligible_for_rehire,
        hris.is_auto_approved as hris_is_auto_approved,
        hris.confirmed_timeoff_value_to_be_paid_out as hris_confirmed_timeoff_value_to_be_paid_out,
        hris.confirmed_timeoff_unit as hris_confirmed_timeoff_unit
    from ic_eor_and_peo as iep
        full outer join hris_generic as hris
            on iep.contract_id = hris.contract_id

),

final as (

    select

        -- Primary Key
        ac.termination_id,

        -- ID's
        ac.contract_id,
        ac.termination_reason_id,
        ac.termination_impact_id,
        t.organization_id,
        ac.ic_termination_initiated_by_profile_id,
        ac.ic_termination_letter_id,
        ac.ic_termination_letter_file_id,
        ac.hris_termination_responsibility_assignee,
        ac.hris_termination_executed_by,
        ac.hris_termination_agent_profile_id,
        ac.hris_termination_icp_profile_id,
        ac.custom_termination_reason_id,

        -- Strings
        ac.contract_type_main,
        ac.termination_reason,
        term_impact.termination_impact,
        ac.termination_type,
        ac.termination_description,
        ac.ic_termination_frequency,
        ac.ic_termination_initiated_by_side,
        ac.ic_termination_cancel_signature_reason,
        ac.ic_termination_signature_requirement_type,
        ac.hris_termination_status,
        ac.hris_termination_additional_details,
        ac.hris_termination_state,
        ac.hris_termination_payroll_type,
        ac.hris_termination_severance_state,
        ac.hris_termination_severance_type,
        ac.hris_termination_severance_time_unit,
        ac.hris_termination_severance_currency,
        ac.hris_eligible_for_rehire_reason,
        ac.hris_confirmed_timeoff_unit,

        -- Numerics
        ac.hris_termination_severance_amount,
        ac.hris_termination_confirmed_vacation_days_used,
        ac.hris_termination_confirmed_vacation_days_to_be_paid_out,
        ac.hris_termination_total_processing_minutes,
        ac.hris_termination_minutes_to_submit_termination_request,
        ac.hris_confirmed_timeoff_value_to_be_paid_out,

        -- Booleans
        ac.is_termination_executed,
        ac.is_termination_addressable,
        ac.ic_is_termination_letter_signed,
        ac.hris_termination_is_voluntary,
        ac.hris_termination_confirmed_client_notification,
        ac.hris_termination_is_termination_marked_open,
        ac.hris_termination_is_vacation_days_confirmed_with_client,
        ac.hris_termination_is_severance_confirmed_with_icp,
        ac.hris_termination_is_end_date_confirmed_with_client,
        ac.hris_is_eligible_for_rehire,
        ac.is_eligible_for_rehire,
        ac.hris_is_auto_approved,
        wt.is_terminated_via_ui_worker_termination_flow,

        -- Dates
        -- If termination_end_date is in the past but termination has not yet been executed, nullify termination_end_date
        iff(ac.is_termination_executed or ac.termination_end_date::date > current_date, ac.termination_end_date::date, null) as termination_end_date,
        ac.termination_desired_end_date::date as termination_desired_end_date,
        ac.hris_termination_last_date_of_work::date as hris_termination_last_date_of_work,

        -- Timestamps
        ac.termination_created_at,
        ac.termination_updated_at,
        ac.ic_termination_letter_client_signed_at,
        ac.ic_termination_letter_worker_signed_at,
        ac.ic_termination_letter_signed_at,
        ac.ic_termination_letter_created_at,
        ac.hris_termination_client_confirmed_at,
        ac.hris_termination_prm_confirmed_at

    from all_contracts as ac
        inner join contracts as c
            on ac.contract_id = c.contract_id
        left join {{ ref('stg_deel_public__teams') }} as t
            on c.team_id = t.team_id
        left join {{ ref('stg_deel_public__termination_impacts') }} as term_impact
            on ac.termination_impact_id = term_impact.termination_impact_id
        left join {{ ref('int_deel_hr_worker_contract_terminations') }} as wt
            on ac.termination_id::varchar = wt.worker_termination_id
    qualify row_number() over (partition by ac.contract_id order by ac.termination_created_at desc) = 1  --temp fix: keep the last created row

)

select *
from final
