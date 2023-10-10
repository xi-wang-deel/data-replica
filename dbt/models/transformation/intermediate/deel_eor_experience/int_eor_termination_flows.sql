{{
  config(
    materialized = 'table',
    unique_key = 'termination_id',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with termination_statuses as (
    select
        tfs.termination_flow_id,
        array_agg(ts.friendly_name) as current_statuses_array
    from {{ ref('stg_deel_eor_experience__termination_flow_status') }} tfs
    left join {{ ref('stg_deel_eor_experience__termination_statuses') }} ts on ts.status_id = tfs.termination_status_id
    group by 1
),

base_termination_flows as (
    select

      --primary key
        tf.termination_id,

      --ids
        tf.requester_id,
        tf.ex_assignee_id,
        tf.eor_contract_id,
        tf.old_termination_id,
        tf.xstate_template_id,
        tf.resignation_template_id,

      --strings
        tf.prm_status,
        tf.severance_state,
        tf.final_invoice_type,
        tf.pto_state,
        tf.legal_fee_state,
        tf.triggered_by,
        tf.cancelled_by,
        tf.type,
        tf.status,
        tf.csm_review_step__status,
        tf.legal_review_step__status,
        tf.deposit_refund_step__status,
        tf.end_details_step__status,
        tf.documents_step__status,
        tf.legal_review_step__severance_type,
        tf.request_step__reason,
        tf.request_step__additional_reason,
        tf.request_step__reason_detail,
        tf.request_step__severance_type,
        u.email as ex_assignee_email,
        case
            when ts.current_statuses_array::text ilike '%Termination Cancelled%' then 'Cancelled'
            when ts.current_statuses_array::text ilike '%Termination Completed%' then 'Completed'
            when ts.current_statuses_array::text ilike '%Employee Resignation Request%' then 'Request step'
            when ts.current_statuses_array::text ilike '%EXReview Step%' then 'EX review step'
            when ts.current_statuses_array::text ilike '%CSM Review%' and ts.current_statuses_array::text not ilike '%CSM Review Not Needed%' then 'CSM review step'
            when ts.current_statuses_array::text ilike '%Legal Review%' and ts.current_statuses_array::text not ilike '%Legal Review Not Needed%' then 'Legal review step'
            when ts.current_statuses_array::text ilike any('%Resignation Step%', '%Awaiting Resignation Letter Signature%') and ts.current_statuses_array::text not ilike '%Resignation Step Not Needed%' then 'Resignation step'
            when ts.current_statuses_array::text ilike '%End Details%' then 'End details step'
            when ts.current_statuses_array::text ilike '%Offboarding Payments%' then 'Offboarding payments step'
            when ts.current_statuses_array::text ilike '%Documents%' then 'Documents step'
            when ts.current_statuses_array::text ilike '%Unenrollment%' then 'Unenrollment step'
            when ts.current_statuses_array::text ilike '%Offcycle Invoice%' then 'Off cycle step'
            when ts.current_statuses_array::text ilike '%Fee And Adjustments%' then 'Fee and adjustments step'
            when ts.current_statuses_array::text ilike any('%Deposit Refund%', '%Awaiting CronJob Execution%', '%Awaiting Refund Execution%', '%Awaiting Refund Trigger%', '%Awaiting Deposit Confirmation%') then 'Deposit refund step'
        end as active_termination_step,
        case
            when ts.current_statuses_array::text ilike '%Awaiting Ex Assignee%' then 'AWAITING_EX_REVIEW'
            when ts.current_statuses_array::text ilike '%Documents%' and tf.documents_step__status = 'AWAITING_EMPLOYEE_SIGN' then 'AWAITING_EMPLOYEE_SIGNATURE'
            when ts.current_statuses_array::text ilike '%Documents%' and tf.documents_step__status = 'EMPLOYEE_SIGNED' then 'CONFIRMED_EMPLOYEE_SIGNED'
            when ts.current_statuses_array::text ilike '%Documents%' and tf.documents_step__is_employee_informed = false then 'AWAITING_CLIENT_EMPLOYEE_NOTIFICATION'
            when ts.current_statuses_array::text ilike '%Documents%' then 'AWAITING_TERMINATION_DOCS_CONFIRMATION'
            when ts.current_statuses_array::text ilike '%Offboarding Payments%' then 'AWAITING_OFFBOARDING_PAYMENTS_CONFIRMATION'
            when ts.current_statuses_array::text ilike '%End Details%' then 'AWAITING_END_DETAILS_CONFIRMATION'
            when ts.current_statuses_array::text ilike '%Unenrollment%' then 'AWAITING_UNENROLLMENT_CONFIRMATION'
        end as hrx_actionable_step,

      --numerics
        tf.severance_amount,
        tf.pto_amount,
        tf.legal_fee_amount,
        tf.time_off_used_in_days,
        tf.request_step__severance_amount,

      --booleans
        tf.is_sensitive,
        tf.ex_review_step__is_csm_input_required,
        tf.ex_review_step__is_legal_input_required,
        tf.documents_step__is_employee_informed,
        tf.is_migrated,
        tf.offboarding_payments_step__is_severance_confirmed,
        tf.has_client_provided_consent_to_get_hired,

      --dates
        tf.desired_end_date,
        tf.end_date,

      --timestamps
        tf.cancelled_at,
        tf.created_at,
        tf.updated_at,
        tf.request_step__confirmed_at,
        tf.ex_review_step__confirmed_at,
        tf.csm_review_step__confirmed_at,
        tf.legal_review_step__confirmed_at,
        tf.resignation_step__confirmed_at,
        tf.end_details_step__confirmed_at,
        tf.offboarding_payments_step__confirmed_at,
        tf.documents_step__confirmed_at,
        tf.unenrollment_step__confirmed_at,
        tf.off_cycle_step__confirmed_at,
        tf.fee_and_adjustments_step__confirmed_at,
        tf.deposit_refund_step__confirmed_at,

      --semi structured data
        tf.request_step__time_off_used_in_days_by_year,
        ts.current_statuses_array


    from {{ ref('stg_deel_eor_experience__termination_flows') }} tf
    left join {{ ref('stg_deel_public__users') }} u
        on u.user_id = tf.ex_assignee_id
    left join termination_statuses ts
        on ts.termination_flow_id = tf.termination_id
),

termination_steps_confirmation_dates as (
    select
        termination_id,
        created_at,
        request_step__confirmed_at,
        ex_review_step__confirmed_at,
        csm_review_step__confirmed_at,
        legal_review_step__confirmed_at,
        resignation_step__confirmed_at,
        end_details_step__confirmed_at,
        offboarding_payments_step__confirmed_at,
        documents_step__confirmed_at,
        unenrollment_step__confirmed_at,
        off_cycle_step__confirmed_at,
        fee_and_adjustments_step__confirmed_at,
        deposit_refund_step__confirmed_at,
        active_termination_step
    from
        base_termination_flows
),

unpivoted_termination_steps as (
    select
        termination_id,
        active_termination_step,
        case
            when step_name = 'REQUEST_STEP__CONFIRMED_AT' then 'Request step'
            when step_name = 'EX_REVIEW_STEP__CONFIRMED_AT' then 'EX review step'
            when step_name = 'CSM_REVIEW_STEP__CONFIRMED_AT' then 'CSM review step'
            when step_name = 'LEGAL_REVIEW_STEP__CONFIRMED_AT' then 'Legal review step'
            when step_name = 'RESIGNATION_STEP__CONFIRMED_AT' then 'Resignation step'
            when step_name = 'END_DETAILS_STEP__CONFIRMED_AT' then 'End details step'
            when step_name = 'OFFBOARDING_PAYMENTS_STEP__CONFIRMED_AT' then 'Offboarding payments step'
            when step_name = 'DOCUMENTS_STEP__CONFIRMED_AT' then 'Documents step'
            when step_name = 'UNENROLLMENT_STEP__CONFIRMED_AT' then 'Unenrollment step'
            when step_name = 'OFF_CYCLE_STEP__CONFIRMED_AT' then 'Off cycle step'
            when step_name = 'FEE_AND_ADJUSTMENTS_STEP__CONFIRMED_AT' then 'Fee and adjustments step'
            when step_name = 'DEPOSIT_REFUND_STEP__CONFIRMED_AT' then 'Deposit refund step'
        end as friendly_step_name,
        confirmed_at,
        row_number() over (partition by termination_id order by confirmed_at) as step_order,
        lag(step_name) over (partition by termination_id order by confirmed_at) as previous_confirmed_step_name,
        lag(confirmed_at) over (partition by termination_id order by confirmed_at) as previous_step_confirmed_at,
        confirmed_at = max(confirmed_at) over (partition by termination_id) as is_the_latest_completed_step,
        round(datediff(minutes, lag(confirmed_at) over (partition by termination_id order by confirmed_at), confirmed_at) / 60, 2) as step_duration_hours_to_confirmed,
        {{ datediff_hours_excluding_weekends('previous_step_confirmed_at', 'confirmed_at') }} as step_duration_business_hours_to_confirmed,
        iff(friendly_step_name = active_termination_step and confirmed_at is null, datediff(minutes, lag(confirmed_at) over (partition by termination_id order by confirmed_at), current_timestamp()) / 60, null) as active_step_duration_hours_to_now,
        iff(friendly_step_name = active_termination_step and confirmed_at is null, {{ datediff_hours_excluding_weekends('previous_step_confirmed_at', current_timestamp()) }}, null) as active_step_duration_business_hours_to_now,
        iff(active_termination_step = 'Documents step', {{ datediff_hours_excluding_weekends('previous_step_confirmed_at', current_timestamp()) }} / 24, null) as active_step_documents_duration_business_days

    from
        termination_steps_confirmation_dates
            unpivot (confirmed_at for step_name in (
            created_at,
            request_step__confirmed_at,
            ex_review_step__confirmed_at,
            csm_review_step__confirmed_at,
            legal_review_step__confirmed_at,
            resignation_step__confirmed_at,
            end_details_step__confirmed_at,
            offboarding_payments_step__confirmed_at,
            documents_step__confirmed_at,
            unenrollment_step__confirmed_at,
            off_cycle_step__confirmed_at,
            fee_and_adjustments_step__confirmed_at,
            deposit_refund_step__confirmed_at))
),

steps_duration as (
    select
        termination_id,
        max(iff(is_the_latest_completed_step = true, confirmed_at, null)) as last_step_confirmed_at,
        max(iff(is_the_latest_completed_step = true, friendly_step_name, null)) as last_confirmed_step,
        max(active_step_documents_duration_business_days) as active_step_documents_duration_business_days,

        -- Duration to step confirmed
        max(case when friendly_step_name = 'Request step' then step_duration_hours_to_confirmed end) as request_hours_to_confirmed,
        max(case when friendly_step_name = 'EX review step' then step_duration_hours_to_confirmed end) as ex_review_hours_to_confirmed,
        max(case when friendly_step_name = 'CSM review step' then step_duration_hours_to_confirmed end) as csm_review_hours_to_confirmed,
        max(case when friendly_step_name = 'Legal review step' then step_duration_hours_to_confirmed end) as legal_review_hours_to_confirmed,
        max(case when friendly_step_name = 'Resignation step' then step_duration_hours_to_confirmed end) as resignation_hours_to_confirmed,
        max(case when friendly_step_name = 'End details step' then step_duration_hours_to_confirmed end) as end_details_hours_to_confirmed,
        max(case when friendly_step_name = 'Offboarding payments step' then step_duration_hours_to_confirmed end) as offboarding_payments_hours_to_confirmed,
        max(case when friendly_step_name = 'Documents step' then step_duration_hours_to_confirmed end) as documents_hours_to_confirmed,
        max(case when friendly_step_name = 'Unenrollment step' then step_duration_hours_to_confirmed end) as unenrollment_hours_to_confirmed,
        max(case when friendly_step_name = 'Off cycle step' then step_duration_hours_to_confirmed end) as offcycle_invoice_hours_to_confirmed,
        max(case when friendly_step_name = 'Fee and adjustments step' then step_duration_hours_to_confirmed end) as fee_and_adjustments_hours_to_confirmed,
        max(case when friendly_step_name = 'Deposit refund step' then step_duration_hours_to_confirmed end) as deposit_hours_to_confirmed,

        -- Duration of active step - from start to now
        max(case when friendly_step_name = 'Request step' then active_step_duration_hours_to_now end) as request_active_step_duration_hours_to_now,
        max(case when friendly_step_name = 'EX review step' then active_step_duration_hours_to_now end) as ex_review_active_step_duration_hours_to_now,
        max(case when friendly_step_name = 'CSM review step' then active_step_duration_hours_to_now end) as csm_review_active_step_duration_hours_to_now,
        max(case when friendly_step_name = 'Legal review step' then active_step_duration_hours_to_now end) as legal_review_active_step_duration_hours_to_now,
        max(case when friendly_step_name = 'Resignation step' then active_step_duration_hours_to_now end) as resignation_active_step_duration_hours_to_now,
        max(case when friendly_step_name = 'End details step' then active_step_duration_hours_to_now end) as end_details_active_step_duration_hours_to_now,
        max(case when friendly_step_name = 'Offboarding payments step' then active_step_duration_hours_to_now end) as offboarding_payments_active_step_duration_hours_to_now,
        max(case when friendly_step_name = 'Documents step' then active_step_duration_hours_to_now end) as documents_active_step_duration_hours_to_now,
        max(case when friendly_step_name = 'Unenrollment step' then active_step_duration_hours_to_now end) as unenrollment_active_step_duration_hours_to_now,
        max(case when friendly_step_name = 'Off cycle step' then active_step_duration_hours_to_now end) as offcycle_invoice_active_step_duration_hours_to_now,
        max(case when friendly_step_name = 'Fee and adjustments step' then active_step_duration_hours_to_now end) as fee_and_adjustments_active_step_duration_hours_to_now,
        max(case when friendly_step_name = 'Deposit refund step' then active_step_duration_hours_to_now end) as deposit_active_step_duration_hours_to_now,

        -- Duration to step confirmed - excluding weekends
        max(case when friendly_step_name = 'Request step' then step_duration_business_hours_to_confirmed end) as request_business_hours_to_confirmed,
        max(case when friendly_step_name = 'EX review step' then step_duration_business_hours_to_confirmed end) as ex_review_business_hours_to_confirmed,
        max(case when friendly_step_name = 'CSM review step' then step_duration_business_hours_to_confirmed end) as csm_review_business_hours_to_confirmed,
        max(case when friendly_step_name = 'Legal review step' then step_duration_business_hours_to_confirmed end) as legal_review_business_hours_to_confirmed,
        max(case when friendly_step_name = 'Resignation step' then step_duration_business_hours_to_confirmed end) as resignation_business_hours_to_confirmed,
        max(case when friendly_step_name = 'End details step' then step_duration_business_hours_to_confirmed end) as end_details_business_hours_to_confirmed,
        max(case when friendly_step_name = 'Offboarding payments step' then step_duration_business_hours_to_confirmed end) as offboarding_payments_business_hours_to_confirmed,
        max(case when friendly_step_name = 'Documents step' then step_duration_business_hours_to_confirmed end) as documents_business_hours_to_confirmed,
        max(case when friendly_step_name = 'Unenrollment step' then step_duration_business_hours_to_confirmed end) as unenrollment_business_hours_to_confirmed,
        max(case when friendly_step_name = 'Off cycle step' then step_duration_business_hours_to_confirmed end) as offcycle_invoice_business_hours_to_confirmed,
        max(case when friendly_step_name = 'Fee and adjustments step' then step_duration_business_hours_to_confirmed end) as fee_and_adjustments_business_hours_to_confirmed,
        max(case when friendly_step_name = 'Deposit refund step' then step_duration_business_hours_to_confirmed end) as deposit_business_hours_to_confirmed,

        -- Duration of active step - from start to now - excluding weekends
        max(case when friendly_step_name = 'Request step' then active_step_duration_business_hours_to_now end) as request_active_step_duration_business_hours_to_now,
        max(case when friendly_step_name = 'EX review step' then active_step_duration_business_hours_to_now end) as ex_review_active_step_duration_business_hours_to_now,
        max(case when friendly_step_name = 'CSM review step' then active_step_duration_business_hours_to_now end) as csm_review_active_step_duration_business_hours_to_now,
        max(case when friendly_step_name = 'Legal review step' then active_step_duration_business_hours_to_now end) as legal_review_active_step_duration_business_hours_to_now,
        max(case when friendly_step_name = 'Resignation step' then active_step_duration_business_hours_to_now end) as resignation_active_step_duration_business_hours_to_now,
        max(case when friendly_step_name = 'End details step' then active_step_duration_business_hours_to_now end) as end_details_active_step_duration_business_hours_to_now,
        max(case when friendly_step_name = 'Offboarding payments step' then active_step_duration_business_hours_to_now end) as offboarding_payments_active_step_duration_business_hours_to_now,
        max(case when friendly_step_name = 'Documents step' then active_step_duration_business_hours_to_now end) as documents_active_step_duration_business_hours_to_now,
        max(case when friendly_step_name = 'Unenrollment step' then active_step_duration_business_hours_to_now end) as unenrollment_active_step_duration_business_hours_to_now,
        max(case when friendly_step_name = 'Off cycle step' then active_step_duration_business_hours_to_now end) as offcycle_invoice_active_step_duration_business_hours_to_now,
        max(case when friendly_step_name = 'Fee and adjustments step' then active_step_duration_business_hours_to_now end) as fee_and_adjustments_active_step_duration_business_hours_to_now,
        max(case when friendly_step_name = 'Deposit refund step' then active_step_duration_business_hours_to_now end) as deposit_active_step_duration_business_hours_to_now
    from unpivoted_termination_steps
    group by 1
)

select

      --primary key
        btf.termination_id,

      --ids
        btf.requester_id,
        btf.ex_assignee_id,
        btf.eor_contract_id,
        btf.old_termination_id,
        btf.xstate_template_id,
        btf.resignation_template_id,

      --strings
        btf.prm_status,
        btf.severance_state,
        btf.final_invoice_type,
        btf.pto_state,
        btf.legal_fee_state,
        btf.triggered_by,
        btf.cancelled_by,
        btf.type,
        btf.status,
        btf.csm_review_step__status,
        btf.legal_review_step__status,
        btf.deposit_refund_step__status,
        btf.end_details_step__status,
        btf.documents_step__status,
        btf.legal_review_step__severance_type,
        btf.request_step__reason,
        btf.request_step__additional_reason,
        btf.request_step__reason_detail,
        btf.request_step__severance_type,
        btf.ex_assignee_email,
        btf.active_termination_step,
        btf.hrx_actionable_step,
        sd.last_confirmed_step,

      --numerics
        btf.severance_amount,
        btf.pto_amount,
        btf.legal_fee_amount,
        btf.time_off_used_in_days,
        btf.request_step__severance_amount,

        -- Processing time - hours
        sd.request_hours_to_confirmed,
        sd.ex_review_hours_to_confirmed,
        sd.csm_review_hours_to_confirmed,
        sd.legal_review_hours_to_confirmed,
        sd.resignation_hours_to_confirmed,
        sd.end_details_hours_to_confirmed,
        sd.offboarding_payments_hours_to_confirmed,
        sd.documents_hours_to_confirmed,
        sd.unenrollment_hours_to_confirmed,
        sd.offcycle_invoice_hours_to_confirmed,
        sd.fee_and_adjustments_hours_to_confirmed,
        sd.deposit_hours_to_confirmed,

        datediff(minutes, btf.created_at, btf.unenrollment_step__confirmed_at) / 60 as hours_from_request_to_unenrollment_confirmed,
        coalesce(sd.ex_review_hours_to_confirmed, sd.ex_review_active_step_duration_hours_to_now, 0)
            + coalesce(sd.end_details_hours_to_confirmed, sd.end_details_active_step_duration_hours_to_now, 0)
            + coalesce(sd.offboarding_payments_hours_to_confirmed, sd.offboarding_payments_active_step_duration_hours_to_now, 0)
            + coalesce(sd.documents_hours_to_confirmed, sd.documents_active_step_duration_hours_to_now, 0)
            + coalesce(sd.unenrollment_hours_to_confirmed, sd.unenrollment_active_step_duration_hours_to_now, 0) as employee_experience_processing_time_hours,
        coalesce(sd.ex_review_business_hours_to_confirmed, sd.ex_review_active_step_duration_business_hours_to_now, 0)
            + coalesce(sd.end_details_business_hours_to_confirmed, sd.end_details_active_step_duration_business_hours_to_now, 0)
            + coalesce(sd.offboarding_payments_business_hours_to_confirmed, sd.offboarding_payments_active_step_duration_business_hours_to_now, 0)
            + coalesce(sd.documents_business_hours_to_confirmed, sd.documents_active_step_duration_business_hours_to_now, 0)
            + coalesce(sd.unenrollment_business_hours_to_confirmed, sd.unenrollment_active_step_duration_business_hours_to_now, 0) as employee_experience_processing_time_business_hours,
        sd.active_step_documents_duration_business_days,

      --booleans
        btf.is_sensitive,
        btf.ex_review_step__is_csm_input_required,
        btf.ex_review_step__is_legal_input_required,
        btf.documents_step__is_employee_informed,
        btf.is_migrated,
        btf.offboarding_payments_step__is_severance_confirmed,
        btf.has_client_provided_consent_to_get_hired,

      --dates
        btf.desired_end_date,
        btf.end_date,

      --timestamps
        btf.cancelled_at,
        btf.created_at,
        btf.updated_at,
        btf.request_step__confirmed_at,
        btf.ex_review_step__confirmed_at,
        btf.csm_review_step__confirmed_at,
        btf.legal_review_step__confirmed_at,
        btf.resignation_step__confirmed_at,
        btf.end_details_step__confirmed_at,
        btf.offboarding_payments_step__confirmed_at,
        btf.documents_step__confirmed_at,
        btf.unenrollment_step__confirmed_at,
        btf.off_cycle_step__confirmed_at,
        btf.fee_and_adjustments_step__confirmed_at,
        btf.deposit_refund_step__confirmed_at,
        sd.last_step_confirmed_at,

      --semi structured data
        btf.request_step__time_off_used_in_days_by_year,
        btf.current_statuses_array

from base_termination_flows btf
left join steps_duration sd on sd.termination_id = btf.termination_id
