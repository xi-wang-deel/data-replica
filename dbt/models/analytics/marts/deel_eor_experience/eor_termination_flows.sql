-- eor_termination_flows.sql

{{
  config(
    materialized = 'table',
    unique_key = 'termination_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_eor_experience',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
  )
}}

with final as (
    select

        --primary key
        termination_id,

        --ids
        requester_id,
        ex_assignee_id,
        eor_contract_id,
        old_termination_id,
        xstate_template_id,
        resignation_template_id,

        --strings
        prm_status,
        severance_state,
        final_invoice_type,
        pto_state,
        legal_fee_state,
        triggered_by,
        cancelled_by,
        type,
        status,
        csm_review_step__status,
        legal_review_step__status,
        deposit_refund_step__status,
        end_details_step__status,
        documents_step__status,
        legal_review_step__severance_type,
        request_step__reason,
        request_step__additional_reason,
        request_step__reason_detail,
        request_step__severance_type,
        ex_assignee_email,
        active_termination_step,
        hrx_actionable_step,
        last_confirmed_step,

        --numerics
        severance_amount,
        pto_amount,
        legal_fee_amount,
        time_off_used_in_days,
        request_step__severance_amount,

        -- Processing time - hours
        request_hours_to_confirmed,
        ex_review_hours_to_confirmed,
        csm_review_hours_to_confirmed,
        legal_review_hours_to_confirmed,
        resignation_hours_to_confirmed,
        end_details_hours_to_confirmed,
        offboarding_payments_hours_to_confirmed,
        documents_hours_to_confirmed,
        unenrollment_hours_to_confirmed,
        offcycle_invoice_hours_to_confirmed,
        fee_and_adjustments_hours_to_confirmed,
        deposit_hours_to_confirmed,
        hours_from_request_to_unenrollment_confirmed,
        employee_experience_processing_time_hours,
        employee_experience_processing_time_business_hours,
        active_step_documents_duration_business_days,

        --booleans
        is_sensitive,
        is_addressable,
        ex_review_step__is_csm_input_required,
        ex_review_step__is_legal_input_required,
        documents_step__is_employee_informed,
        is_migrated,
        offboarding_payments_step__is_severance_confirmed,
        has_client_provided_consent_to_get_hired,

        --dates
        desired_end_date,
        end_date,

        --timestamps
        cancelled_at,
        created_at,
        updated_at,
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
        deposit_refund_step__sent_at,
        last_step_confirmed_at,

        --semi structured data
        request_step__time_off_used_in_days_by_year,
        current_statuses_array

    from {{ ref('int_eor_termination_flows') }}
)

select *
from final
