-- int_eor_termination_flows.sql

{{
  config(
    materialized = 'table',
    unique_key = 'termination_id',
    schema = 'contracts',
    tags = ['hourly']
  )
}}

with termination_statuses as (
    select
        termination_flow_status.termination_flow_id,
        array_agg(termination_statuses.friendly_name) as current_statuses_array
    from {{ ref('stg_deel_eor_experience__termination_flow_status') }} as termination_flow_status
        left join
            {{ ref('stg_deel_eor_experience__termination_statuses') }} as termination_statuses on
            termination_flow_status.termination_status_id = termination_statuses.status_id
    group by 1
),

termination_logs as (

    select

        ttl.termination_flow_id,
        min(case when tsn.friendly_name = 'Termination Completed' then ttl.created_at end) as deposit_refund_step__sent_at

    from {{ ref('stg_deel_eor_experience__termination_transition_logs') }} as ttl
        left join {{ ref('stg_deel_eor_experience__termination_statuses') }} as tsn
            on ttl.next_status_id = tsn.status_id
    group by 1
),

base_termination_flows as (
    select

        --primary key
        termination_flows.termination_id,

        --ids
        termination_flows.requester_id,
        termination_flows.ex_assignee_id,
        termination_flows.eor_contract_id,
        ec.contract_id,
        termination_flows.old_termination_id,
        termination_flows.xstate_template_id,
        termination_flows.resignation_template_id,
        termination_flows.termination_impact_id,
        termination_flows.custom_termination_reason_id,

        --strings
        termination_flows.prm_status,
        termination_flows.severance_state,
        termination_flows.final_invoice_type,
        termination_flows.pto_state,
        termination_flows.legal_fee_state,
        termination_flows.triggered_by,
        termination_flows.cancelled_by,
        termination_flows.type,
        termination_flows.status,
        termination_flows.csm_review_step__status,
        termination_flows.legal_review_step__status,
        termination_flows.deposit_refund_step__status,
        termination_flows.end_details_step__status,
        termination_flows.documents_step__status,
        termination_flows.legal_review_step__severance_type,
        termination_flows.request_step__reason,
        termination_flows.request_step__additional_reason,
        termination_flows.request_step__reason_detail,
        termination_flows.request_step__severance_type,
        users.email as ex_assignee_email,
        case
            when
                termination_statuses.current_statuses_array::text ilike '%Termination Cancelled%' then 'Cancelled'
            when
                termination_statuses.current_statuses_array::text ilike '%Termination Completed%' then 'Completed'
            when
                termination_statuses.current_statuses_array::text ilike '%Employee Resignation Request%' then 'Request step'
            when
                termination_statuses.current_statuses_array::text ilike '%EXReview Step%' then 'EX review step'
            when
                termination_statuses.current_statuses_array::text ilike '%CSM Review%'
                and termination_statuses.current_statuses_array::text not ilike '%CSM Review Not Needed%'
                then 'CSM review step'
            when
                termination_statuses.current_statuses_array::text ilike '%Legal Review%'
                and termination_statuses.current_statuses_array::text not ilike '%Legal Review Not Needed%'
                then 'Legal review step'
            when
                termination_statuses.current_statuses_array::text ilike any (
                    '%Resignation Step%',
                    '%Awaiting Resignation Letter Signature%'
                ) and termination_statuses.current_statuses_array::text not ilike '%Resignation Step Not Needed%' then 'Resignation step'
            when
                termination_statuses.current_statuses_array::text ilike '%End Details%' then 'End details step'
            when
                termination_statuses.current_statuses_array::text ilike '%Offboarding Payments%' then 'Offboarding payments step'
            when
                termination_statuses.current_statuses_array::text ilike '%Documents%' then 'Documents step'
            when
                termination_statuses.current_statuses_array::text ilike '%Unenrollment%' then 'Unenrollment step'
            when
                termination_statuses.current_statuses_array::text ilike '%Offcycle Invoice%' then 'Off cycle step'
            when
                termination_statuses.current_statuses_array::text ilike '%Fee And Adjustments%' then 'Fee and adjustments step'
            when
                termination_statuses.current_statuses_array::text ilike any (
                    '%Deposit Refund%',
                    '%Awaiting CronJob Execution%',
                    '%Awaiting Refund Execution%',
                    '%Awaiting Refund Trigger%',
                    '%Awaiting Deposit Confirmation%'
                ) then 'Deposit refund step'
        end as active_termination_step,
        case
            when
                termination_statuses.current_statuses_array::text ilike '%Awaiting Ex Assignee%' then 'AWAITING_EX_REVIEW'
            when
                termination_statuses.current_statuses_array::text ilike '%Documents%'
                and termination_flows.documents_step__status = 'AWAITING_EMPLOYEE_SIGN'
                then 'AWAITING_EMPLOYEE_SIGNATURE'
            when
                termination_statuses.current_statuses_array::text ilike '%Documents%' and termination_flows.documents_step__status = 'EMPLOYEE_SIGNED'
                then 'CONFIRMED_EMPLOYEE_SIGNED'
            when
                termination_statuses.current_statuses_array::text ilike '%Documents%'
                and termination_flows.documents_step__is_employee_informed = false
                then 'AWAITING_CLIENT_EMPLOYEE_NOTIFICATION'
            when
                termination_statuses.current_statuses_array::text ilike '%Documents%' then 'AWAITING_TERMINATION_DOCS_CONFIRMATION'
            when
                termination_statuses.current_statuses_array::text ilike '%Offboarding Payments%' then 'AWAITING_OFFBOARDING_PAYMENTS_CONFIRMATION'
            when
                termination_statuses.current_statuses_array::text ilike '%End Details%' then 'AWAITING_END_DETAILS_CONFIRMATION'
            when
                termination_statuses.current_statuses_array::text ilike '%Unenrollment%' then 'AWAITING_UNENROLLMENT_CONFIRMATION'
        end as hrx_actionable_step,
        termination_flows.client_document_sharing_method_on_country,

        --numerics
        termination_flows.severance_amount,
        termination_flows.pto_amount,
        termination_flows.legal_fee_amount,
        termination_flows.time_off_used_in_days,
        termination_flows.request_step__severance_amount,
        termination_flows.time_off_scheduled_until_end_date_hrx,
        termination_flows.time_off_scheduled_until_end_date_client,

        --booleans
        termination_flows.is_sensitive,
        termination_flows.is_addressable,
        termination_flows.ex_review_step__is_csm_input_required,
        termination_flows.ex_review_step__is_legal_input_required,
        termination_flows.documents_step__is_employee_informed,
        termination_flows.is_migrated,
        termination_flows.offboarding_payments_step__is_severance_confirmed,
        termination_flows.has_client_provided_consent_to_get_hired,
        termination_flows.is_employee_staying_with_deel,
        termination_flows.client_documents_sent_offline,
        termination_flows.employee_documents_sent_offline,
        termination_flows.is_deel_pto_confirmed,
        termination_flows.is_employee_sign_off_enabled_on_country,
        termination_flows.is_pto_auto_confirmed,
        termination_flows.has_client_accepted_resignation_request,
        termination_flows.is_eligible_for_rehire,
        termination_flows.is_automated_resignation_flow_enabled_on_country,

        --dates
        termination_flows.desired_end_date,
        termination_flows.end_date,

        --timestamps
        termination_flows.cancelled_at,
        termination_flows.created_at,
        termination_flows.updated_at,
        termination_flows.request_step__confirmed_at,
        termination_flows.ex_review_step__confirmed_at,
        termination_flows.csm_review_step__confirmed_at,
        termination_flows.legal_review_step__confirmed_at,
        termination_flows.resignation_step__confirmed_at,
        termination_flows.end_details_step__confirmed_at,
        termination_flows.offboarding_payments_step__confirmed_at,
        coalesce(termination_flows.documents_step__confirmed_at, termination_flows.employee_sign_off__confirmed_at) as documents_step__confirmed_at,
        termination_flows.unenrollment_step__confirmed_at,
        termination_flows.off_cycle_step__confirmed_at,
        termination_flows.fee_and_adjustments_step__confirmed_at,
        termination_flows.deposit_refund_step__confirmed_at,
        termination_logs.deposit_refund_step__sent_at,
        termination_flows.pto_auto_confirmed_at,
        termination_flows.client_submitted_pto_at as client_accepted_resignation_at,

        --semi structured data
        termination_flows.request_step__time_off_used_in_days_by_year,
        termination_statuses.current_statuses_array


    from {{ ref('stg_deel_eor_experience__termination_flows') }} as termination_flows
        left join {{ ref('stg_deel_public__users') }} as users
            on termination_flows.ex_assignee_id = users.user_id
        left join termination_statuses
            on termination_flows.termination_id = termination_statuses.termination_flow_id
        left join termination_logs
            on termination_flows.termination_id = termination_logs.termination_flow_id
        left join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on termination_flows.eor_contract_id = ec.eor_contract_id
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
            when
                step_name = 'EX_REVIEW_STEP__CONFIRMED_AT' then 'EX review step'
            when
                step_name = 'CSM_REVIEW_STEP__CONFIRMED_AT' then 'CSM review step'
            when
                step_name = 'LEGAL_REVIEW_STEP__CONFIRMED_AT' then 'Legal review step'
            when
                step_name = 'RESIGNATION_STEP__CONFIRMED_AT' then 'Resignation step'
            when
                step_name = 'END_DETAILS_STEP__CONFIRMED_AT' then 'End details step'
            when
                step_name = 'OFFBOARDING_PAYMENTS_STEP__CONFIRMED_AT' then 'Offboarding payments step'
            when
                step_name = 'DOCUMENTS_STEP__CONFIRMED_AT' then 'Documents step'
            when
                step_name = 'UNENROLLMENT_STEP__CONFIRMED_AT' then 'Unenrollment step'
            when
                step_name = 'OFF_CYCLE_STEP__CONFIRMED_AT' then 'Off cycle step'
            when
                step_name = 'FEE_AND_ADJUSTMENTS_STEP__CONFIRMED_AT' then 'Fee and adjustments step'
            when
                step_name = 'DEPOSIT_REFUND_STEP__CONFIRMED_AT' then 'Deposit refund step'
        end as friendly_step_name,
        confirmed_at,
        row_number() over (
            partition by termination_id order by confirmed_at
        ) as step_order,
        lag(
            step_name
        ) over (
            partition by termination_id order by confirmed_at
        ) as previous_confirmed_step_name,
        lag(
            confirmed_at
        ) over (
            partition by termination_id order by confirmed_at
        ) as previous_step_confirmed_at,
        confirmed_at = max(
            confirmed_at
        ) over (partition by termination_id) as is_the_latest_completed_step,
        round(
            datediff(
                minutes,
                lag(
                    confirmed_at
                ) over (partition by termination_id order by confirmed_at),
                confirmed_at
            ) / 60,
            2
        ) as step_duration_hours_to_confirmed,
        {{ datediff_hours_excluding_weekends('previous_step_confirmed_at', 'confirmed_at') }} as step_duration_business_hours_to_confirmed,
        iff(
            friendly_step_name = active_termination_step and confirmed_at is null,
            datediff(
                minutes,
                lag(
                    confirmed_at
                ) over (partition by termination_id order by confirmed_at),
                current_timestamp()
            ) / 60,
            null
        ) as active_step_duration_hours_to_now,
        iff(
            friendly_step_name = active_termination_step and confirmed_at is null,
            {{ datediff_hours_excluding_weekends('previous_step_confirmed_at', current_timestamp()) }},
            null
        ) as active_step_duration_business_hours_to_now,
        iff(
            active_termination_step = 'Documents step',
            {{ datediff_hours_excluding_weekends('previous_step_confirmed_at', current_timestamp()) }} / 24,
            null
        ) as active_step_documents_duration_business_days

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
            deposit_refund_step__confirmed_at
        ))
),

steps_duration as (
    select
        termination_id,
        max(
            iff(is_the_latest_completed_step = true, confirmed_at, null)
        ) as last_step_confirmed_at,
        max(
            iff(is_the_latest_completed_step = true, friendly_step_name, null)
        ) as last_confirmed_step,
        max(
            active_step_documents_duration_business_days
        ) as active_step_documents_duration_business_days,

        -- Duration to step confirmed
        max(
            case
                when
                    friendly_step_name = 'Request step' then step_duration_hours_to_confirmed
            end
        ) as request_hours_to_confirmed,
        max(
            case
                when
                    friendly_step_name = 'EX review step' then step_duration_hours_to_confirmed
            end
        ) as ex_review_hours_to_confirmed,
        max(
            case
                when
                    friendly_step_name = 'CSM review step' then step_duration_hours_to_confirmed
            end
        ) as csm_review_hours_to_confirmed,
        max(
            case
                when
                    friendly_step_name = 'Legal review step' then step_duration_hours_to_confirmed
            end
        ) as legal_review_hours_to_confirmed,
        max(
            case
                when
                    friendly_step_name = 'Resignation step' then step_duration_hours_to_confirmed
            end
        ) as resignation_hours_to_confirmed,
        max(
            case
                when
                    friendly_step_name = 'End details step' then step_duration_hours_to_confirmed
            end
        ) as end_details_hours_to_confirmed,
        max(
            case
                when
                    friendly_step_name = 'Offboarding payments step' then step_duration_hours_to_confirmed
            end
        ) as offboarding_payments_hours_to_confirmed,
        max(
            case
                when
                    friendly_step_name = 'Documents step' then step_duration_hours_to_confirmed
            end
        ) as documents_hours_to_confirmed,
        max(
            case
                when
                    friendly_step_name = 'Unenrollment step' then step_duration_hours_to_confirmed
            end
        ) as unenrollment_hours_to_confirmed,
        max(
            case
                when
                    friendly_step_name = 'Off cycle step' then step_duration_hours_to_confirmed
            end
        ) as offcycle_invoice_hours_to_confirmed,
        max(
            case
                when
                    friendly_step_name = 'Fee and adjustments step' then step_duration_hours_to_confirmed
            end
        ) as fee_and_adjustments_hours_to_confirmed,
        max(
            case
                when
                    friendly_step_name = 'Deposit refund step' then step_duration_hours_to_confirmed
            end
        ) as deposit_hours_to_confirmed,

        -- Duration of active step - from start to now
        max(
            case
                when
                    friendly_step_name = 'Request step' then active_step_duration_hours_to_now
            end
        ) as request_active_step_duration_hours_to_now,
        max(
            case
                when
                    friendly_step_name = 'EX review step' then active_step_duration_hours_to_now
            end
        ) as ex_review_active_step_duration_hours_to_now,
        max(
            case
                when
                    friendly_step_name = 'CSM review step' then active_step_duration_hours_to_now
            end
        ) as csm_review_active_step_duration_hours_to_now,
        max(
            case
                when
                    friendly_step_name = 'Legal review step' then active_step_duration_hours_to_now
            end
        ) as legal_review_active_step_duration_hours_to_now,
        max(
            case
                when
                    friendly_step_name = 'Resignation step' then active_step_duration_hours_to_now
            end
        ) as resignation_active_step_duration_hours_to_now,
        max(
            case
                when
                    friendly_step_name = 'End details step' then active_step_duration_hours_to_now
            end
        ) as end_details_active_step_duration_hours_to_now,
        max(
            case
                when
                    friendly_step_name = 'Offboarding payments step' then active_step_duration_hours_to_now
            end
        ) as offboarding_payments_active_step_duration_hours_to_now,
        max(
            case
                when
                    friendly_step_name = 'Documents step' then active_step_duration_hours_to_now
            end
        ) as documents_active_step_duration_hours_to_now,
        max(
            case
                when
                    friendly_step_name = 'Unenrollment step' then active_step_duration_hours_to_now
            end
        ) as unenrollment_active_step_duration_hours_to_now,
        max(
            case
                when
                    friendly_step_name = 'Off cycle step' then active_step_duration_hours_to_now
            end
        ) as offcycle_invoice_active_step_duration_hours_to_now,
        max(
            case
                when
                    friendly_step_name = 'Fee and adjustments step' then active_step_duration_hours_to_now
            end
        ) as fee_and_adjustments_active_step_duration_hours_to_now,
        max(
            case
                when
                    friendly_step_name = 'Deposit refund step' then active_step_duration_hours_to_now
            end
        ) as deposit_active_step_duration_hours_to_now,

        -- Duration to step confirmed - excluding weekends
        max(
            case
                when
                    friendly_step_name = 'Request step' then step_duration_business_hours_to_confirmed
            end
        ) as request_business_hours_to_confirmed,
        max(
            case
                when
                    friendly_step_name = 'EX review step' then step_duration_business_hours_to_confirmed
            end
        ) as ex_review_business_hours_to_confirmed,
        max(
            case
                when
                    friendly_step_name = 'CSM review step' then step_duration_business_hours_to_confirmed
            end
        ) as csm_review_business_hours_to_confirmed,
        max(
            case
                when
                    friendly_step_name = 'Legal review step' then step_duration_business_hours_to_confirmed
            end
        ) as legal_review_business_hours_to_confirmed,
        max(
            case
                when
                    friendly_step_name = 'Resignation step' then step_duration_business_hours_to_confirmed
            end
        ) as resignation_business_hours_to_confirmed,
        max(
            case
                when
                    friendly_step_name = 'End details step' then step_duration_business_hours_to_confirmed
            end
        ) as end_details_business_hours_to_confirmed,
        max(
            case
                when
                    friendly_step_name = 'Offboarding payments step' then step_duration_business_hours_to_confirmed
            end
        ) as offboarding_payments_business_hours_to_confirmed,
        max(
            case
                when
                    friendly_step_name = 'Documents step' then step_duration_business_hours_to_confirmed
            end
        ) as documents_business_hours_to_confirmed,
        max(
            case
                when
                    friendly_step_name = 'Unenrollment step' then step_duration_business_hours_to_confirmed
            end
        ) as unenrollment_business_hours_to_confirmed,
        max(
            case
                when
                    friendly_step_name = 'Off cycle step' then step_duration_business_hours_to_confirmed
            end
        ) as offcycle_invoice_business_hours_to_confirmed,
        max(
            case
                when
                    friendly_step_name = 'Fee and adjustments step' then step_duration_business_hours_to_confirmed
            end
        ) as fee_and_adjustments_business_hours_to_confirmed,
        max(
            case
                when
                    friendly_step_name = 'Deposit refund step' then step_duration_business_hours_to_confirmed
            end
        ) as deposit_business_hours_to_confirmed,

        -- Duration of active step - from start to now - excluding weekends
        max(
            case
                when
                    friendly_step_name = 'Request step' then active_step_duration_business_hours_to_now
            end
        ) as request_active_step_duration_business_hours_to_now,
        max(
            case
                when
                    friendly_step_name = 'EX review step' then active_step_duration_business_hours_to_now
            end
        ) as ex_review_active_step_duration_business_hours_to_now,
        max(
            case
                when
                    friendly_step_name = 'CSM review step' then active_step_duration_business_hours_to_now
            end
        ) as csm_review_active_step_duration_business_hours_to_now,
        max(
            case
                when
                    friendly_step_name = 'Legal review step' then active_step_duration_business_hours_to_now
            end
        ) as legal_review_active_step_duration_business_hours_to_now,
        max(
            case
                when
                    friendly_step_name = 'Resignation step' then active_step_duration_business_hours_to_now
            end
        ) as resignation_active_step_duration_business_hours_to_now,
        max(
            case
                when
                    friendly_step_name = 'End details step' then active_step_duration_business_hours_to_now
            end
        ) as end_details_active_step_duration_business_hours_to_now,
        max(
            case
                when
                    friendly_step_name = 'Offboarding payments step' then active_step_duration_business_hours_to_now
            end
        ) as offboarding_payments_active_step_duration_business_hours_to_now,
        max(
            case
                when
                    friendly_step_name = 'Documents step' then active_step_duration_business_hours_to_now
            end
        ) as documents_active_step_duration_business_hours_to_now,
        max(
            case
                when
                    friendly_step_name = 'Unenrollment step' then active_step_duration_business_hours_to_now
            end
        ) as unenrollment_active_step_duration_business_hours_to_now,
        max(
            case
                when
                    friendly_step_name = 'Off cycle step' then active_step_duration_business_hours_to_now
            end
        ) as offcycle_invoice_active_step_duration_business_hours_to_now,
        max(
            case
                when
                    friendly_step_name = 'Fee and adjustments step' then active_step_duration_business_hours_to_now
            end
        ) as fee_and_adjustments_active_step_duration_business_hours_to_now,
        max(
            case
                when
                    friendly_step_name = 'Deposit refund step' then active_step_duration_business_hours_to_now
            end
        ) as deposit_active_step_duration_business_hours_to_now
    from unpivoted_termination_steps
    group by 1
),

support_threads as (

    select distinct termination_flow_id
    from {{ ref('stg_deel_eor_experience__termination_support_thread_messages') }}

),

final as (
    select

        --primary key
        base_termination_flows.termination_id,

        --ids
        base_termination_flows.requester_id,
        base_termination_flows.ex_assignee_id,
        base_termination_flows.eor_contract_id,
        base_termination_flows.contract_id,
        base_termination_flows.old_termination_id,
        base_termination_flows.xstate_template_id,
        base_termination_flows.resignation_template_id,
        base_termination_flows.termination_impact_id,
        base_termination_flows.custom_termination_reason_id,

        --strings
        base_termination_flows.prm_status,
        base_termination_flows.severance_state,
        base_termination_flows.final_invoice_type,
        base_termination_flows.pto_state,
        base_termination_flows.legal_fee_state,
        base_termination_flows.triggered_by,
        base_termination_flows.cancelled_by,
        base_termination_flows.type,
        base_termination_flows.status,
        base_termination_flows.csm_review_step__status,
        base_termination_flows.legal_review_step__status,
        base_termination_flows.deposit_refund_step__status,
        base_termination_flows.end_details_step__status,
        base_termination_flows.documents_step__status,
        base_termination_flows.legal_review_step__severance_type,
        base_termination_flows.request_step__reason,
        base_termination_flows.request_step__additional_reason,
        base_termination_flows.request_step__reason_detail,
        base_termination_flows.request_step__severance_type,
        base_termination_flows.ex_assignee_email,
        base_termination_flows.active_termination_step,
        base_termination_flows.hrx_actionable_step,
        steps_duration.last_confirmed_step,
        case
            when base_termination_flows.unenrollment_step__confirmed_at is not null then 'Confirmed'
            else 'Not confirmed'
        end as unenrollment_status,
        case
            when base_termination_flows.deposit_refund_step__confirmed_at is not null then 'Confirmed'
            else 'Not confirmed'
        end as deposit_refund_status,
        case
            when
                base_termination_flows.status in ('PROCESSING', 'AWAITING_TRIAGE', 'AWAITING_PROCESSING')
                and steps_duration.active_step_documents_duration_business_days > 10
                then 'Documents being processed longer than 10 b-days.'
            when
                base_termination_flows.status in ('PROCESSING', 'AWAITING_TRIAGE', 'AWAITING_PROCESSING')
                and datediff('hour', base_termination_flows.created_at, current_timestamp()) / 24 > 14
                then 'Requested over 14 days ago.'
        end as aged_or_expired_category,
        case
            when base_termination_flows.fee_and_adjustments_step__confirmed_at is not null then 'Confirmed'
            else 'Not confirmed'
        end as fees_and_adjustments_status,
        case
            when base_termination_flows.off_cycle_step__confirmed_at is not null then 'Confirmed'
            else 'Not confirmed'
        end as off_cycle_status,

        --numerics
        base_termination_flows.severance_amount,
        base_termination_flows.pto_amount,
        base_termination_flows.legal_fee_amount,
        base_termination_flows.time_off_used_in_days,
        base_termination_flows.request_step__severance_amount,
        base_termination_flows.time_off_scheduled_until_end_date_hrx,
        base_termination_flows.time_off_scheduled_until_end_date_client,

        -- Processing time - hours
        steps_duration.request_hours_to_confirmed,
        steps_duration.ex_review_hours_to_confirmed,
        steps_duration.csm_review_hours_to_confirmed,
        steps_duration.legal_review_hours_to_confirmed,
        steps_duration.resignation_hours_to_confirmed,
        steps_duration.end_details_hours_to_confirmed,
        steps_duration.offboarding_payments_hours_to_confirmed,
        steps_duration.documents_hours_to_confirmed,
        steps_duration.unenrollment_hours_to_confirmed,
        steps_duration.offcycle_invoice_hours_to_confirmed,
        steps_duration.fee_and_adjustments_hours_to_confirmed,
        steps_duration.deposit_hours_to_confirmed,

        datediff(
            minutes, base_termination_flows.created_at, base_termination_flows.unenrollment_step__confirmed_at
        ) / 60 as hours_from_request_to_unenrollment_confirmed,
        coalesce(
            steps_duration.ex_review_hours_to_confirmed,
            steps_duration.ex_review_active_step_duration_hours_to_now,
            0
        )
        + coalesce(
            steps_duration.end_details_hours_to_confirmed,
            steps_duration.end_details_active_step_duration_hours_to_now,
            0
        )
        + coalesce(
            steps_duration.offboarding_payments_hours_to_confirmed,
            steps_duration.offboarding_payments_active_step_duration_hours_to_now,
            0
        )
        + coalesce(
            steps_duration.documents_hours_to_confirmed,
            steps_duration.documents_active_step_duration_hours_to_now,
            0
        )
        + coalesce(
            steps_duration.unenrollment_hours_to_confirmed,
            steps_duration.unenrollment_active_step_duration_hours_to_now,
            0
        ) as employee_experience_processing_time_hours,
        coalesce(
            steps_duration.ex_review_business_hours_to_confirmed,
            steps_duration.ex_review_active_step_duration_business_hours_to_now,
            0
        )
        + coalesce(
            steps_duration.end_details_business_hours_to_confirmed,
            steps_duration.end_details_active_step_duration_business_hours_to_now,
            0
        )
        + coalesce(
            steps_duration.offboarding_payments_business_hours_to_confirmed,
            steps_duration.offboarding_payments_active_step_duration_business_hours_to_now,
            0
        )
        + coalesce(
            steps_duration.documents_business_hours_to_confirmed,
            steps_duration.documents_active_step_duration_business_hours_to_now,
            0
        )
        + coalesce(
            steps_duration.unenrollment_business_hours_to_confirmed,
            steps_duration.unenrollment_active_step_duration_business_hours_to_now,
            0
        ) as employee_experience_processing_time_business_hours,
        steps_duration.active_step_documents_duration_business_days,
        datediff('hour', base_termination_flows.end_date, current_timestamp()) / 24 as days_since_end_date,
        datediff('hour', base_termination_flows.created_at, base_termination_flows.documents_step__confirmed_at)
            as time_from_created_to_documents_confirmed,
        case
            when base_termination_flows.offboarding_payments_step__confirmed_at is null then 'Not confirmed'
            when
                base_termination_flows.severance_amount is not null
                and base_termination_flows.offboarding_payments_step__is_severance_confirmed
                then base_termination_flows.severance_amount::varchar
            when
                base_termination_flows.offboarding_payments_step__confirmed_at is not null
                and base_termination_flows.severance_amount is null
                and base_termination_flows.severance_state = 'TBD'
                and base_termination_flows.legal_review_step__severance_type = 'CASH'
                then
                    case
                        when base_termination_flows.type = 'TERMINATION' then base_termination_flows.severance_amount::varchar
                        when base_termination_flows.type = 'RESIGNATION' then base_termination_flows.severance_amount::varchar
                        else 'Not confirmed'
                    end
            else 'Not confirmed'
        end as confirmed_severance_amount,
        datediff('hour', base_termination_flows.created_at, current_timestamp()) / 24 as days_since_created,

        --booleans
        base_termination_flows.is_sensitive,
        base_termination_flows.is_addressable,
        base_termination_flows.ex_review_step__is_csm_input_required,
        base_termination_flows.ex_review_step__is_legal_input_required,
        base_termination_flows.documents_step__is_employee_informed,
        base_termination_flows.is_migrated,
        base_termination_flows.offboarding_payments_step__is_severance_confirmed,
        base_termination_flows.has_client_provided_consent_to_get_hired,
        base_termination_flows.is_employee_staying_with_deel,
        case
            when base_termination_flows.type = 'TERMINATION' and base_termination_flows.documents_step__is_employee_informed then true
            when base_termination_flows.type = 'TERMINATION' then false
        end as is_employee_notified_by_client,
        fees_and_adjustments_status = 'Confirmed' or off_cycle_status = 'Confirmed' as is_final_invoice_confirmed,
        base_termination_flows.status in ('PROCESSING', 'AWAITING_TRIAGE', 'AWAITING_PROCESSING')
        and steps_duration.active_step_documents_duration_business_days > 10
        or datediff('hour', base_termination_flows.created_at, current_timestamp()) / 24 > 14 as is_aged_or_expired,
        base_termination_flows.type = 'TERMINATION'
        and hours_from_request_to_unenrollment_confirmed > 10 * 24 as is_termination_general_duration_sla_breached,
        base_termination_flows.type = 'TERMINATION' and employee_experience_processing_time_hours > 72 as is_termination_ex_duration_sla_breached,
        base_termination_flows.type = 'RESIGNATION'
        and hours_from_request_to_unenrollment_confirmed > 5 * 24 as is_resignation_general_duration_sla_breached,
        base_termination_flows.type = 'RESIGNATION' and employee_experience_processing_time_hours > 48 as is_resignation_ex_duration_sla_breached,
        base_termination_flows.type = 'TERMINATION'
        and employee_experience_processing_time_business_hours > 72 as is_termination_ex_duration_excluding_weekends_sla_breached,
        base_termination_flows.type = 'RESIGNATION'
        and employee_experience_processing_time_business_hours > 48 as is_resignation_ex_duration_excluding_weekends_sla_breached,
        case
            when base_termination_flows.client_document_sharing_method_on_country in ('ON_PLATFORM_EMPLOYEE_COMMUNICATION', 'ON_PLATFORM')
                then coalesce(base_termination_flows.client_documents_sent_offline, false)
            when base_termination_flows.client_document_sharing_method_on_country = 'OFFLINE' then true
        end as client_documents_sent_offline,
        case
            when base_termination_flows.is_employee_sign_off_enabled_on_country = true
                then coalesce(base_termination_flows.employee_documents_sent_offline, false)
            when base_termination_flows.is_employee_sign_off_enabled_on_country = false then true
        end as employee_documents_sent_offline,
        base_termination_flows.is_deel_pto_confirmed,
        base_termination_flows.is_pto_auto_confirmed,
        base_termination_flows.has_client_accepted_resignation_request,
        base_termination_flows.is_eligible_for_rehire,
        support_threads.termination_flow_id is not null as has_support_thread,
        base_termination_flows.is_automated_resignation_flow_enabled_on_country,

        --dates
        base_termination_flows.desired_end_date,
        base_termination_flows.end_date,

        --timestamps
        base_termination_flows.cancelled_at,
        base_termination_flows.created_at,
        base_termination_flows.updated_at,
        base_termination_flows.request_step__confirmed_at,
        base_termination_flows.ex_review_step__confirmed_at,
        base_termination_flows.csm_review_step__confirmed_at,
        base_termination_flows.legal_review_step__confirmed_at,
        base_termination_flows.resignation_step__confirmed_at,
        base_termination_flows.end_details_step__confirmed_at,
        base_termination_flows.offboarding_payments_step__confirmed_at,
        base_termination_flows.documents_step__confirmed_at,
        base_termination_flows.unenrollment_step__confirmed_at,
        base_termination_flows.off_cycle_step__confirmed_at,
        base_termination_flows.fee_and_adjustments_step__confirmed_at,
        base_termination_flows.deposit_refund_step__confirmed_at,
        base_termination_flows.deposit_refund_step__sent_at,
        base_termination_flows.pto_auto_confirmed_at,
        base_termination_flows.client_accepted_resignation_at,
        steps_duration.last_step_confirmed_at,
        coalesce(base_termination_flows.fee_and_adjustments_step__confirmed_at, base_termination_flows.off_cycle_step__confirmed_at)
            as off_cycle_or_fee_and_adjustments_step__confirmed,
        case
            when base_termination_flows.offboarding_payments_step__confirmed_at is null then 'Not confirmed'
            when
                base_termination_flows.offboarding_payments_step__confirmed_at is not null
                and base_termination_flows.severance_amount is null
                and base_termination_flows.severance_state = 'TBD'
                and base_termination_flows.legal_review_step__severance_type != 'CASH'
                and base_termination_flows.legal_review_step__severance_type is not null
                then
                    case
                        when
                            base_termination_flows.type = 'TERMINATION'
                            then
                                concat(
                                    base_termination_flows.severance_amount::varchar, ' ', base_termination_flows.legal_review_step__severance_type
                                )
                        when
                            base_termination_flows.type = 'RESIGNATION'
                            then
                                concat(
                                    base_termination_flows.severance_amount::varchar, ' ', base_termination_flows.legal_review_step__severance_type
                                )
                    end
            else 'Not confirmed'
        end as confirmed_severance_time,
        case
            when
                confirmed_severance_time ilike '%day%'
                then dateadd('day', split_part(confirmed_severance_time, ' ', 0), base_termination_flows.end_date)
            when
                confirmed_severance_time ilike '%week%'
                then dateadd('week', split_part(confirmed_severance_time, ' ', 0), base_termination_flows.end_date)
            when
                confirmed_severance_time ilike '%month%'
                then dateadd('month', split_part(confirmed_severance_time, ' ', 0), base_termination_flows.end_date)
            when
                confirmed_severance_time ilike '%year%'
                then dateadd('year', split_part(confirmed_severance_time, ' ', 0), base_termination_flows.end_date)
            else base_termination_flows.end_date
        end as notice_end,

        --semi structured data
        base_termination_flows.request_step__time_off_used_in_days_by_year,
        base_termination_flows.current_statuses_array

    from base_termination_flows
        left join steps_duration
            on base_termination_flows.termination_id = steps_duration.termination_id
        left join support_threads
            on base_termination_flows.termination_id = support_threads.termination_flow_id
)

select *
from final
