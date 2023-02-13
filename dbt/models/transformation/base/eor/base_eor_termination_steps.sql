{{ config(
    materialized = "table",
    schema = "base",
    tags = ["hourly", "eor"]
)
}}
with termination_steps as (
    select
        eor_termination_id,
        label,
        owner,
        step_order,
        created_at,
        deleted_at,
        updated_at,
        status,
        confirmed_at,
        data,
        lag(step_order) over(partition by eor_termination_id order by confirmed_at) as previous_confirmed_step_number,
        lag(label) over(partition by eor_termination_id order by confirmed_at) as previous_confirmed_label,
        lag(confirmed_at) over(partition by eor_termination_id order by confirmed_at) as previous_step_confirmed_at,
        datediff(minutes, lag(confirmed_at) over(partition by eor_termination_id order by confirmed_at), confirmed_at) / 60 as step_duration_hours_to_confirmed,
        {{ datediff_hours_excluding_weekends('previous_step_confirmed_at', 'confirmed_at') }} as step_duration_business_hours_to_confirmed,
        iff(status = 'ACTIVE', datediff(minutes, lag(confirmed_at) over(partition by eor_termination_id order by confirmed_at), current_timestamp()) / 60, null) as active_step_duration_hours_to_now,
        iff(status = 'ACTIVE', {{ datediff_hours_excluding_weekends('previous_step_confirmed_at', current_timestamp()) }}, null) as active_step_duration_business_hours_to_now
    from {{ active_snapshot('eor_termination_steps_snapshot') }}
),

termination_steps_pivot as (
select
        eor_termination_id,
        -- Duration to step confirmed
        max(case when label = 'REQUEST' then step_duration_hours_to_confirmed end) as request_hours_to_confirmed,
        max(case when label = 'EX_REVIEW' then step_duration_hours_to_confirmed end) as ex_review_hours_to_confirmed,
        max(case when label = 'CSM_REVIEW' then step_duration_hours_to_confirmed end) as csm_review_hours_to_confirmed,
        max(case when label = 'LEGAL_REVIEW' then step_duration_hours_to_confirmed end) as legal_review_hours_to_confirmed,
        max(case when label = 'RESIGNATION' then step_duration_hours_to_confirmed end) as resignation_hours_to_confirmed,
        max(case when label = 'END_DETAILS' then step_duration_hours_to_confirmed end) as end_details_hours_to_confirmed,
        max(case when label = 'OFFBOARDING_PAYMENTS' then step_duration_hours_to_confirmed end) as offboarding_payments_hours_to_confirmed,
        max(case when label = 'DOCUMENTS' then step_duration_hours_to_confirmed end) as documents_hours_to_confirmed,
        max(case when label = 'UNENROLLMENT' then step_duration_hours_to_confirmed end) as unenrollment_hours_to_confirmed,
        max(case when label = 'OFFCYCLE_INVOICE' then step_duration_hours_to_confirmed end) as offcycle_invoice_hours_to_confirmed,
        max(case when label = 'FEE_AND_ADJUSTMENTS' then step_duration_hours_to_confirmed end) as fee_and_adjustments_hours_to_confirmed,
        max(case when label = 'DEPOSIT_REFUND' then step_duration_hours_to_confirmed end) as deposit_hours_to_confirmed,

        -- Duration of active step - from start to now
        max(case when label = 'REQUEST' then active_step_duration_hours_to_now end) as request_active_step_duration_hours_to_now,
        max(case when label = 'EX_REVIEW' then active_step_duration_hours_to_now end) as ex_review_active_step_duration_hours_to_now,
        max(case when label = 'CSM_REVIEW' then active_step_duration_hours_to_now end) as csm_review_active_step_duration_hours_to_now,
        max(case when label = 'LEGAL_REVIEW' then active_step_duration_hours_to_now end) as legal_review_active_step_duration_hours_to_now,
        max(case when label = 'RESIGNATION' then active_step_duration_hours_to_now end) as resignation_active_step_duration_hours_to_now,
        max(case when label = 'END_DETAILS' then active_step_duration_hours_to_now end) as end_details_active_step_duration_hours_to_now,
        max(case when label = 'OFFBOARDING_PAYMENTS' then active_step_duration_hours_to_now end) as offboarding_payments_active_step_duration_hours_to_now,
        max(case when label = 'DOCUMENTS' then active_step_duration_hours_to_now end) as documents_active_step_duration_hours_to_now,
        max(case when label = 'UNENROLLMENT' then active_step_duration_hours_to_now end) as unenrollment_active_step_duration_hours_to_now,
        max(case when label = 'OFFCYCLE_INVOICE' then active_step_duration_hours_to_now end) as offcycle_invoice_active_step_duration_hours_to_now,
        max(case when label = 'FEE_AND_ADJUSTMENTS' then active_step_duration_hours_to_now end) as fee_and_adjustments_active_step_duration_hours_to_now,
        max(case when label = 'DEPOSIT_REFUND' then active_step_duration_hours_to_now end) as deposit_active_step_duration_hours_to_now,

        -- Duration to step confirmed - excluding weekends
        max(case when label = 'REQUEST' then step_duration_business_hours_to_confirmed end) as request_business_hours_to_confirmed,
        max(case when label = 'EX_REVIEW' then step_duration_business_hours_to_confirmed end) as ex_review_business_hours_to_confirmed,
        max(case when label = 'CSM_REVIEW' then step_duration_business_hours_to_confirmed end) as csm_review_business_hours_to_confirmed,
        max(case when label = 'LEGAL_REVIEW' then step_duration_business_hours_to_confirmed end) as legal_review_business_hours_to_confirmed,
        max(case when label = 'RESIGNATION' then step_duration_business_hours_to_confirmed end) as resignation_business_hours_to_confirmed,
        max(case when label = 'END_DETAILS' then step_duration_business_hours_to_confirmed end) as end_details_business_hours_to_confirmed,
        max(case when label = 'OFFBOARDING_PAYMENTS' then step_duration_business_hours_to_confirmed end) as offboarding_payments_business_hours_to_confirmed,
        max(case when label = 'DOCUMENTS' then step_duration_business_hours_to_confirmed end) as documents_business_hours_to_confirmed,
        max(case when label = 'UNENROLLMENT' then step_duration_business_hours_to_confirmed end) as unenrollment_business_hours_to_confirmed,
        max(case when label = 'OFFCYCLE_INVOICE' then step_duration_business_hours_to_confirmed end) as offcycle_invoice_business_hours_to_confirmed,
        max(case when label = 'FEE_AND_ADJUSTMENTS' then step_duration_business_hours_to_confirmed end) as fee_and_adjustments_business_hours_to_confirmed,
        max(case when label = 'DEPOSIT_REFUND' then step_duration_business_hours_to_confirmed end) as deposit_business_hours_to_confirmed,

        -- Duration of active step - from start to now - excluding weekends
        max(case when label = 'REQUEST' then active_step_duration_business_hours_to_now end) as request_active_step_duration_business_hours_to_now,
        max(case when label = 'EX_REVIEW' then active_step_duration_business_hours_to_now end) as ex_review_active_step_duration_business_hours_to_now,
        max(case when label = 'CSM_REVIEW' then active_step_duration_business_hours_to_now end) as csm_review_active_step_duration_business_hours_to_now,
        max(case when label = 'LEGAL_REVIEW' then active_step_duration_business_hours_to_now end) as legal_review_active_step_duration_business_hours_to_now,
        max(case when label = 'RESIGNATION' then active_step_duration_business_hours_to_now end) as resignation_active_step_duration_business_hours_to_now,
        max(case when label = 'END_DETAILS' then active_step_duration_business_hours_to_now end) as end_details_active_step_duration_business_hours_to_now,
        max(case when label = 'OFFBOARDING_PAYMENTS' then active_step_duration_business_hours_to_now end) as offboarding_payments_active_step_duration_business_hours_to_now,
        max(case when label = 'DOCUMENTS' then active_step_duration_business_hours_to_now end) as documents_active_step_duration_business_hours_to_now,
        max(case when label = 'UNENROLLMENT' then active_step_duration_business_hours_to_now end) as unenrollment_active_step_duration_business_hours_to_now,
        max(case when label = 'OFFCYCLE_INVOICE' then active_step_duration_business_hours_to_now end) as offcycle_invoice_active_step_duration_business_hours_to_now,
        max(case when label = 'FEE_AND_ADJUSTMENTS' then active_step_duration_business_hours_to_now end) as fee_and_adjustments_active_step_duration_business_hours_to_now,
        max(case when label = 'DEPOSIT_REFUND' then active_step_duration_business_hours_to_now end) as deposit_active_step_duration_business_hours_to_now,

        max(case when label = 'REQUEST' then previous_step_confirmed_at end) as request_step_start_timestamp,
        max(case when label = 'EX_REVIEW' then previous_step_confirmed_at end) as ex_review_step_start_timestamp,
        max(case when label = 'CSM_REVIEW' then previous_step_confirmed_at end) as csm_review_step_start_timestamp,
        max(case when label = 'LEGAL_REVIEW' then previous_step_confirmed_at end) as legal_review_step_start_timestamp,
        max(case when label = 'RESIGNATION' then previous_step_confirmed_at end) as resignation_step_start_timestamp,
        max(case when label = 'END_DETAILS' then previous_step_confirmed_at end) as end_details_step_start_timestamp,
        max(case when label = 'OFFBOARDING_PAYMENTS' then previous_step_confirmed_at end) as offboarding_payments_step_start_timestamp,
        max(case when label = 'DOCUMENTS' then previous_step_confirmed_at end) as documents_step_start_timestamp,
        max(case when label = 'UNENROLLMENT' then previous_step_confirmed_at end) as unenrollment_step_start_timestamp,
        max(case when label = 'OFFCYCLE_INVOICE' then previous_step_confirmed_at end) as offcycle_invoice_step_start_timestamp,
        max(case when label = 'FEE_AND_ADJUSTMENTS' then previous_step_confirmed_at end) as fee_and_adjustments_step_start_timestamp,
        max(case when label = 'DEPOSIT_REFUND' then previous_step_confirmed_at end) as deposit_step_start_timestamp,


        max(case when label = 'REQUEST' then owner end) as step_0_request_owner,
        max(case when label = 'EX_REVIEW' then owner end) as step_1_ex_review_owner,
        max(case when label = 'CSM_REVIEW' then owner end) as step_2_csm_review_owner,
        max(case when label = 'LEGAL_REVIEW' then owner end) as step_3_legal_review_owner,
        max(case when label = 'RESIGNATION' then owner end) as step_4_resignation_owner,
        max(case when label = 'END_DETAILS' then owner end) as step_5_end_details_owner,
        max(case when label = 'OFFBOARDING_PAYMENTS' then owner end) as step_6_offboarding_payments_owner,
        max(case when label = 'DOCUMENTS' then owner end) as step_7_documents_owner,
        max(case when label = 'UNENROLLMENT' then owner end) as step_8_unenrollment_owner,
        max(case when label = 'OFFCYCLE_INVOICE' then owner end) as step_9_offcycle_invoice_owner,
        max(case when label = 'FEE_AND_ADJUSTMENTS' then owner end) as step_10_fee_and_adjustments_owner,
        max(case when label = 'DEPOSIT_REFUND' then owner end) as step_11_deposit_refund_owner,

        max(case when label = 'REQUEST' then created_at end) as step_0_request_created_at,
        max(case when label = 'EX_REVIEW' then created_at end) as step_1_ex_review_created_at,
        max(case when label = 'CSM_REVIEW' then created_at end) as step_2_csm_review_created_at,
        max(case when label = 'LEGAL_REVIEW' then created_at end) as step_3_legal_review_created_at,
        max(case when label = 'RESIGNATION' then created_at end) as step_4_resignation_created_at,
        max(case when label = 'END_DETAILS' then created_at end) as step_5_end_details_created_at,
        max(case when label = 'OFFBOARDING_PAYMENTS' then created_at end) as step_6_offboarding_payments_created_at,
        max(case when label = 'DOCUMENTS' then created_at end) as step_7_documents_created_at,
        max(case when label = 'UNENROLLMENT' then created_at end) as step_8_unenrollment_created_at,
        max(case when label = 'OFFCYCLE_INVOICE' then created_at end) as step_9_offcycle_invoice_created_at,
        max(case when label = 'FEE_AND_ADJUSTMENTS' then created_at end) as step_10_fee_and_adjustments_created_at,
        max(case when label = 'DEPOSIT_REFUND' then created_at end) as step_11_deposit_refund_created_at,
        max(case when label = 'REQUEST' then deleted_at end) as step_0_request_deleted_at,
        max(case when label = 'EX_REVIEW' then deleted_at end) as step_1_ex_review_deleted_at,
        max(case when label = 'CSM_REVIEW' then deleted_at end) as step_2_csm_review_deleted_at,
        max(case when label = 'LEGAL_REVIEW' then deleted_at end) as step_3_legal_review_deleted_at,
        max(case when label = 'RESIGNATION' then deleted_at end) as step_4_resignation_deleted_at,
        max(case when label = 'END_DETAILS' then deleted_at end) as step_5_end_details_deleted_at,
        max(case when label = 'OFFBOARDING_PAYMENTS' then deleted_at end) as step_6_offboarding_payments_deleted_at,
        max(case when label = 'DOCUMENTS' then deleted_at end) as step_7_documents_deleted_at,
        max(case when label = 'UNENROLLMENT' then deleted_at end) as step_8_unenrollment_deleted_at,
        max(case when label = 'OFFCYCLE_INVOICE' then deleted_at end) as step_9_offcycle_invoice_deleted_at,
        max(case when label = 'FEE_AND_ADJUSTMENTS' then deleted_at end) as step_10_fee_and_adjustments_deleted_at,
        max(case when label = 'DEPOSIT_REFUND' then deleted_at end) as step_11_deposit_refund_deleted_at,
        max(case when label = 'REQUEST' then updated_at end) as step_0_request_updated_at,
        max(case when label = 'EX_REVIEW' then updated_at end) as step_1_ex_review_updated_at,
        max(case when label = 'CSM_REVIEW' then updated_at end) as step_2_csm_review_updated_at,
        max(case when label = 'LEGAL_REVIEW' then updated_at end) as step_3_legal_review_updated_at,
        max(case when label = 'RESIGNATION' then updated_at end) as step_4_resignation_updated_at,
        max(case when label = 'END_DETAILS' then updated_at end) as step_5_end_details_updated_at,
        max(case when label = 'OFFBOARDING_PAYMENTS' then updated_at end) as step_6_offboarding_payments_updated_at,
        max(case when label = 'DOCUMENTS' then updated_at end) as step_7_documents_updated_at,
        max(case when label = 'UNENROLLMENT' then updated_at end) as step_8_unenrollment_updated_at,
        max(case when label = 'OFFCYCLE_INVOICE' then updated_at end) as step_9_offcycle_invoice_updated_at,
        max(case when label = 'FEE_AND_ADJUSTMENTS' then updated_at end) as step_10_fee_and_adjustments_updated_at,
        max(case when label = 'DEPOSIT_REFUND' then updated_at end) as step_11_deposit_refund_updated_at,
        max(case when label = 'REQUEST' then status end) as step_0_request_status,
        max(case when label = 'EX_REVIEW' then status end) as step_1_ex_review_status,
        max(case when label = 'CSM_REVIEW' then status end) as step_2_csm_review_status,
        max(case when label = 'LEGAL_REVIEW' then status end) as step_3_legal_review_status,
        max(case when label = 'RESIGNATION' then status end) as step_4_resignation_status,
        max(case when label = 'END_DETAILS' then status end) as step_5_end_details_status,
        max(case when label = 'OFFBOARDING_PAYMENTS' then status end) as step_6_offboarding_payments_status,
        max(case when label = 'DOCUMENTS' then status end) as step_7_documents_status,
        max(case when label = 'UNENROLLMENT' then status end) as step_8_unenrollment_status,
        max(case when label = 'OFFCYCLE_INVOICE' then status end) as step_9_offcycle_invoice_status,
        max(case when label = 'FEE_AND_ADJUSTMENTS' then status end) as step_10_fee_and_adjustments_status,
        max(case when label = 'DEPOSIT_REFUND' then status end) as step_11_deposit_refund_status,
        max(case when label = 'REQUEST' then confirmed_at end) as step_0_request_confirmed_at,
        max(case when label = 'EX_REVIEW' then confirmed_at end) as step_1_ex_review_confirmed_at,
        max(case when label = 'CSM_REVIEW' then confirmed_at end) as step_2_csm_review_confirmed_at,
        max(case when label = 'LEGAL_REVIEW' then confirmed_at end) as step_3_legal_review_confirmed_at,
        max(case when label = 'RESIGNATION' then confirmed_at end) as step_4_resignation_confirmed_at,
        max(case when label = 'END_DETAILS' then confirmed_at end) as step_5_end_details_confirmed_at,
        max(case when label = 'OFFBOARDING_PAYMENTS' then confirmed_at end) as step_6_offboarding_payments_confirmed_at,
        max(case when label = 'DOCUMENTS' then confirmed_at end) as step_7_documents_confirmed_at,
        max(case when label = 'UNENROLLMENT' then confirmed_at end) as step_8_unenrollment_confirmed_at,
        max(case when label = 'OFFCYCLE_INVOICE' then confirmed_at end) as step_9_offcycle_invoice_confirmed_at,
        max(case when label = 'FEE_AND_ADJUSTMENTS' then confirmed_at end) as step_10_fee_and_adjustments_confirmed_at,
        max(case when label = 'DEPOSIT_REFUND' then confirmed_at end) as step_11_deposit_refund_confirmed_at,
        max(case when label = 'EX_REVIEW' then data['isCSMInputRequired'] end) as step_1_ex_review_data_iscsminputrequired,
        max(case when label = 'EX_REVIEW' then data['isLegalInputRequired'] end ) as step_1_ex_review_data_islegalinputrequired,
        max(case when label = 'REQUEST' then data['isEmployeeNotified'] end) as step_0_request_data_isemployeenotified,
        max(case when label = 'LEGAL_REVIEW' then data['endingType'] end)::varchar as step_3_legal_review_data_endingtype,
        max(case when label = 'END_DETAILS' then data['endingType'] end)::varchar as step_5_end_details_data_endingtype,
        max(case when label = 'CSM_REVIEW' then data['notes'] end) as step_2_csm_review_data_notes,
        max(case when label = 'REQUEST' then data['notes'] end) as step_0_request_data_notes,
        max(case when label = 'OFFBOARDING_PAYMENTS' then data['ptoTimeOffDaysUsed'] end)::float as step_6_offboarding_payments_data_ptotimeoffdaysused,
        max(case when label = 'REQUEST' then data['severanceAmount'] end)::float as step_0_request_data_severanceamount,
        max(case when label = 'REQUEST' then data['severanceType'] end)::varchar as step_0_request_data_severancetype,
        max(case when label = 'LEGAL_REVIEW' then data['severanceAmount'] end)::float as step_3_legal_review_data_severanceamount,
        max(case when label = 'LEGAL_REVIEW' then data['severanceType'] end)::varchar as step_3_legal_review_data_severancetype,
        max(case when label = 'OFFBOARDING_PAYMENTS' then data['severanceAmount'] end)::float as step_6_offboarding_payments_data_severanceamount,
        max(case when label = 'OFFBOARDING_PAYMENTS' then data['severanceConfirmation'] end) as step_6_offboarding_payments_data_severanceconfirmation,
        max(case when label = 'OFFBOARDING_PAYMENTS' then data['severanceState'] end) as step_6_offboarding_payments_data_severancestate,
        max(case when label = 'END_DETAILS' then data['finalInvoiceType'] end)::varchar as step_5_end_details_data_finalinvoicetype,
        max(case when label = 'DOCUMENTS' then data['isEmployeeInformed'] end)::varchar as step_7_documents_data_isemployeeinformed,
        max(case when label = 'REQUEST' then data['reasonDetail'] end)::varchar as step_0_request_data_reasondetail,
        max(case when label = 'REQUEST' then data['reason'] end)::varchar as step_0_request_data_reason
from termination_steps
group by 1
),

notes_1 as (
select
    eor_termination_id,
    created_at,
    message
from {{ source('deel_public', 'eor_termination_notes') }}
order by created_at
),

notes_2 as (
select
    eor_termination_id,
    array_to_string(array_agg(distinct message),',') as termination_notes
from notes_1
group by 1
)

select
    tsp.eor_termination_id,
    tsp.step_0_request_owner,
    tsp.step_0_request_created_at,
    tsp.step_0_request_updated_at,
    tsp.step_0_request_deleted_at,
    tsp.step_0_request_status,
    tsp.step_0_request_confirmed_at,
    tsp.step_0_request_data_isemployeenotified,
    tsp.step_0_request_data_severancetype,
    tsp.step_0_request_data_severanceamount,
    tsp.step_0_request_data_reasondetail,
    tsp.step_0_request_data_reason,
    tsp.step_1_ex_review_owner,
    tsp.step_1_ex_review_created_at,
    tsp.step_1_ex_review_updated_at,
    tsp.step_1_ex_review_deleted_at,
    tsp.step_1_ex_review_status,
    tsp.step_1_ex_review_confirmed_at,
    tsp.step_1_ex_review_data_iscsminputrequired,
    tsp.step_1_ex_review_data_islegalinputrequired,
    tsp.step_2_csm_review_owner,
    tsp.step_2_csm_review_created_at,
    tsp.step_2_csm_review_updated_at,
    tsp.step_2_csm_review_deleted_at,
    tsp.step_2_csm_review_status,
    tsp.step_2_csm_review_confirmed_at,
    tsp.step_3_legal_review_owner,
    tsp.step_3_legal_review_created_at,
    tsp.step_3_legal_review_updated_at,
    tsp.step_3_legal_review_deleted_at,
    tsp.step_3_legal_review_status,
    tsp.step_3_legal_review_confirmed_at,
    tsp.step_3_legal_review_data_endingtype,
    tsp.step_3_legal_review_data_severancetype,
    tsp.step_3_legal_review_data_severanceamount,
    tsp.step_4_resignation_owner,
    tsp.step_4_resignation_created_at,
    tsp.step_4_resignation_updated_at,
    tsp.step_4_resignation_deleted_at,
    tsp.step_4_resignation_status,
    tsp.step_4_resignation_confirmed_at,
    tsp.step_5_end_details_owner,
    tsp.step_5_end_details_created_at,
    tsp.step_5_end_details_updated_at,
    tsp.step_5_end_details_deleted_at,
    tsp.step_5_end_details_status,
    tsp.step_5_end_details_confirmed_at,
    tsp.step_5_end_details_data_endingtype,
    tsp.step_5_end_details_data_finalinvoicetype,
    tsp.step_6_offboarding_payments_owner,
    tsp.step_6_offboarding_payments_created_at,
    tsp.step_6_offboarding_payments_updated_at,
    tsp.step_6_offboarding_payments_deleted_at,
    tsp.step_6_offboarding_payments_status,
    tsp.step_6_offboarding_payments_confirmed_at,
    tsp.step_6_offboarding_payments_data_ptotimeoffdaysused,
    tsp.step_6_offboarding_payments_data_severanceamount,
    tsp.step_6_offboarding_payments_data_severanceconfirmation,
    tsp.step_6_offboarding_payments_data_severancestate,
    tsp.step_7_documents_owner,
    tsp.step_7_documents_created_at,
    tsp.step_7_documents_updated_at,
    tsp.step_7_documents_deleted_at,
    tsp.step_7_documents_status,
    tsp.step_7_documents_confirmed_at,
    tsp.step_7_documents_data_isemployeeinformed,
    tsp.step_8_unenrollment_owner,
    tsp.step_8_unenrollment_created_at,
    tsp.step_8_unenrollment_updated_at,
    tsp.step_8_unenrollment_deleted_at,
    tsp.step_8_unenrollment_status,
    tsp.step_8_unenrollment_confirmed_at,
    tsp.step_9_offcycle_invoice_owner,
    tsp.step_9_offcycle_invoice_created_at,
    tsp.step_9_offcycle_invoice_updated_at,
    tsp.step_9_offcycle_invoice_deleted_at,
    tsp.step_9_offcycle_invoice_status,
    tsp.step_9_offcycle_invoice_confirmed_at,
    tsp.step_10_fee_and_adjustments_owner,
    tsp.step_10_fee_and_adjustments_created_at,
    tsp.step_10_fee_and_adjustments_updated_at,
    tsp.step_10_fee_and_adjustments_deleted_at,
    tsp.step_10_fee_and_adjustments_status,
    tsp.step_10_fee_and_adjustments_confirmed_at,
    tsp.step_11_deposit_refund_owner,
    tsp.step_11_deposit_refund_created_at,
    tsp.step_11_deposit_refund_updated_at,
    tsp.step_11_deposit_refund_deleted_at,
    tsp.step_11_deposit_refund_status,
    tsp.step_11_deposit_refund_confirmed_at,
    n2.termination_notes,
    coalesce(tsp.step_11_deposit_refund_confirmed_at, tsp.step_10_fee_and_adjustments_confirmed_at, tsp.step_9_offcycle_invoice_confirmed_at, tsp.step_8_unenrollment_confirmed_at, tsp.step_7_documents_confirmed_at, tsp.step_6_offboarding_payments_confirmed_at, tsp.step_5_end_details_confirmed_at, tsp.step_3_legal_review_confirmed_at, tsp.step_2_csm_review_confirmed_at, tsp.step_1_ex_review_confirmed_at, tsp.step_0_request_confirmed_at) as last_confirmed_step_confirmed_at,
    case
        when tsp.step_11_deposit_refund_confirmed_at is not null then 'deposit_refund'
        when tsp.step_10_fee_and_adjustments_confirmed_at is not null then 'fee_and_adjustments'
        when tsp.step_9_offcycle_invoice_confirmed_at is not null then 'offcycle_invoice'
        when tsp.step_8_unenrollment_confirmed_at is not null then 'unenrollment'
        when tsp.step_7_documents_confirmed_at is not null then 'documents'
        when tsp.step_6_offboarding_payments_confirmed_at is not null then 'offboarding_payments'
        when tsp.step_5_end_details_confirmed_at is not null then 'end_details'
        when tsp.step_3_legal_review_confirmed_at is not null then 'legal_review'
        when tsp.step_2_csm_review_confirmed_at is not null then 'csm_review'
        when tsp.step_1_ex_review_confirmed_at is not null then 'ex_review'
        when tsp.step_0_request_confirmed_at is not null then 'request'
    end as last_confirmed_step,
    case
        when tsp.step_11_deposit_refund_status = 'ACTIVE' then 'deposit_refund'
        when tsp.step_10_fee_and_adjustments_status = 'ACTIVE' then 'fee_and_adjustments'
        when tsp.step_9_offcycle_invoice_status = 'ACTIVE' then 'offcycle_invoice'
        when tsp.step_8_unenrollment_status = 'ACTIVE' then 'unenrollment'
        when tsp.step_7_documents_status = 'ACTIVE' then 'documents'
        when tsp.step_6_offboarding_payments_status = 'ACTIVE' then 'offboarding_payments'
        when tsp.step_5_end_details_status = 'ACTIVE' then 'end_details'
        when tsp.step_3_legal_review_status = 'ACTIVE' then 'legal_review'
        when tsp.step_2_csm_review_status = 'ACTIVE' then 'csm_review'
        when tsp.step_1_ex_review_status = 'ACTIVE' then 'ex_review'
        when tsp.step_0_request_status = 'ACTIVE' then 'request'
    end as current_active_step,
    ex_review_hours_to_confirmed as hours_to_complete_step_1,
    csm_review_hours_to_confirmed as hours_to_complete_step_2,
    legal_review_hours_to_confirmed as hours_to_complete_step_3,
    resignation_hours_to_confirmed as hours_to_complete_step_4,
    case
        when tsp.step_0_request_created_at < '2022-09-21' then end_details_hours_to_confirmed
        when tsp.step_0_request_created_at >= '2022-09-21' then documents_hours_to_confirmed
    end as hours_to_complete_step_5,
    case
        when tsp.step_0_request_created_at < '2022-09-21' then offboarding_payments_hours_to_confirmed
        when tsp.step_0_request_created_at >= '2022-09-21' then end_details_hours_to_confirmed
    end as hours_to_complete_step_6,
    case
        when tsp.step_0_request_created_at < '2022-09-21' then documents_hours_to_confirmed
        when tsp.step_0_request_created_at >= '2022-09-21' then offboarding_payments_hours_to_confirmed
    end as hours_to_complete_step_7,
    unenrollment_hours_to_confirmed as hours_to_complete_step_8,
    offcycle_invoice_hours_to_confirmed as hours_to_complete_step_9,
    fee_and_adjustments_hours_to_confirmed as hours_to_complete_step_10,
    deposit_hours_to_confirmed as hours_to_complete_step_11,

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

    datediff(minutes, tsp.step_0_request_confirmed_at, tsp.step_8_unenrollment_confirmed_at) / 60 as hours_to_unenrollment_confirmed,
    coalesce(ex_review_hours_to_confirmed, ex_review_active_step_duration_hours_to_now, 0)
        + coalesce(end_details_hours_to_confirmed, end_details_active_step_duration_hours_to_now, 0)
        + coalesce(offboarding_payments_hours_to_confirmed, offboarding_payments_active_step_duration_hours_to_now, 0)
        + coalesce(documents_hours_to_confirmed, documents_active_step_duration_hours_to_now, 0)
        + coalesce(unenrollment_hours_to_confirmed, unenrollment_active_step_duration_hours_to_now, 0) as employee_experience_processing_time_hours,
    coalesce(ex_review_business_hours_to_confirmed, ex_review_active_step_duration_business_hours_to_now, 0)
        + coalesce(end_details_business_hours_to_confirmed, end_details_active_step_duration_business_hours_to_now, 0)
        + coalesce(offboarding_payments_business_hours_to_confirmed, offboarding_payments_active_step_duration_business_hours_to_now, 0)
        + coalesce(documents_business_hours_to_confirmed, documents_active_step_duration_business_hours_to_now, 0)
        + coalesce(unenrollment_business_hours_to_confirmed, unenrollment_active_step_duration_business_hours_to_now, 0) as employee_experience_processing_time_business_hours,
    iff(current_active_step = 'documents', {{ datediff_hours_excluding_weekends('documents_step_start_timestamp', current_timestamp()) }} / 24, null) as active_step_documents_duration_business_days

from termination_steps_pivot tsp
left join notes_2 n2 on n2.eor_termination_id = tsp.eor_termination_id

