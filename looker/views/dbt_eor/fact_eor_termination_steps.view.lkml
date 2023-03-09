view: fact_eor_termination_steps {
  sql_table_name: "DBT_EOR"."FACT_EOR_TERMINATION_STEPS"
    ;;

  dimension: eor_termination_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."EOR_TERMINATION_ID" ;;
  }

  dimension_group: step_0_request_confirmed {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_0_REQUEST_CONFIRMED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_0_request_created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_0_REQUEST_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: step_0_request_data_isemployeenotified {
    type: string
    sql: ${TABLE}."STEP_0_REQUEST_DATA_ISEMPLOYEENOTIFIED" ;;
  }

  dimension: step_0_request_data_severanceamount {
    type: number
    sql: ${TABLE}."STEP_0_REQUEST_DATA_SEVERANCEAMOUNT" ;;
  }

  dimension: step_0_request_data_severancetype {
    type: string
    sql: ${TABLE}."STEP_0_REQUEST_DATA_SEVERANCETYPE" ;;
  }

  dimension: step_0_request_data_reasondetail {
    type: string
    sql: ${TABLE}."STEP_0_REQUEST_DATA_REASONDETAIL" ;;
  }

  dimension: step_0_request_data_reason {
    type: string
    sql: ${TABLE}."STEP_0_REQUEST_DATA_REASON" ;;
  }

  dimension_group: step_0_request_deleted {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_0_REQUEST_DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: step_0_request_owner {
    type: string
    sql: ${TABLE}."STEP_0_REQUEST_OWNER" ;;
  }

  dimension: step_0_request_status {
    type: string
    sql: ${TABLE}."STEP_0_REQUEST_STATUS" ;;
  }

  dimension_group: step_0_request_updated {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_0_REQUEST_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_10_fee_and_adjustments_confirmed {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_10_FEE_AND_ADJUSTMENTS_CONFIRMED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_10_fee_and_adjustments_created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_10_FEE_AND_ADJUSTMENTS_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_10_fee_and_adjustments_deleted {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_10_FEE_AND_ADJUSTMENTS_DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: step_10_fee_and_adjustments_owner {
    type: string
    sql: ${TABLE}."STEP_10_FEE_AND_ADJUSTMENTS_OWNER" ;;
  }

  dimension: step_10_fee_and_adjustments_status {
    type: string
    sql: ${TABLE}."STEP_10_FEE_AND_ADJUSTMENTS_STATUS" ;;
  }

  dimension_group: step_10_fee_and_adjustments_updated {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_10_FEE_AND_ADJUSTMENTS_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_11_deposit_refund_confirmed {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_11_DEPOSIT_REFUND_CONFIRMED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_11_deposit_refund_created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_11_DEPOSIT_REFUND_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_11_deposit_refund_deleted {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_11_DEPOSIT_REFUND_DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: step_11_deposit_refund_owner {
    type: string
    sql: ${TABLE}."STEP_11_DEPOSIT_REFUND_OWNER" ;;
  }

  dimension: step_11_deposit_refund_status {
    type: string
    sql: ${TABLE}."STEP_11_DEPOSIT_REFUND_STATUS" ;;
  }

  dimension_group: step_11_deposit_refund_updated {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_11_DEPOSIT_REFUND_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_1_ex_review_confirmed {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_1_EX_REVIEW_CONFIRMED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_1_ex_review_created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_1_EX_REVIEW_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: step_1_ex_review_data_iscsminputrequired {
    type: string
    sql: ${TABLE}."STEP_1_EX_REVIEW_DATA_ISCSMINPUTREQUIRED" ;;
  }

  dimension: step_1_ex_review_data_islegalinputrequired {
    type: string
    sql: ${TABLE}."STEP_1_EX_REVIEW_DATA_ISLEGALINPUTREQUIRED" ;;
  }

  dimension_group: step_1_ex_review_deleted {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_1_EX_REVIEW_DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: step_1_ex_review_owner {
    type: string
    sql: ${TABLE}."STEP_1_EX_REVIEW_OWNER" ;;
  }

  dimension: step_1_ex_review_status {
    type: string
    sql: ${TABLE}."STEP_1_EX_REVIEW_STATUS" ;;
  }

  dimension_group: step_1_ex_review_updated {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_1_EX_REVIEW_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_2_csm_review_confirmed {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_2_CSM_REVIEW_CONFIRMED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_2_csm_review_created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_2_CSM_REVIEW_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_2_csm_review_deleted {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_2_CSM_REVIEW_DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: step_2_csm_review_owner {
    type: string
    sql: ${TABLE}."STEP_2_CSM_REVIEW_OWNER" ;;
  }

  dimension: step_2_csm_review_status {
    type: string
    sql: ${TABLE}."STEP_2_CSM_REVIEW_STATUS" ;;
  }

  dimension_group: step_2_csm_review_updated {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_2_CSM_REVIEW_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_3_legal_review_confirmed {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_3_LEGAL_REVIEW_CONFIRMED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_3_legal_review_created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_3_LEGAL_REVIEW_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: step_3_legal_review_data_endingtype {
    type: string
    sql: ${TABLE}."STEP_3_LEGAL_REVIEW_DATA_ENDINGTYPE" ;;
  }

  dimension: step_3_legal_review_data_severanceamount {
    type: number
    sql: ${TABLE}."STEP_3_LEGAL_REVIEW_DATA_SEVERANCEAMOUNT" ;;
  }

  dimension: step_3_legal_review_data_severancetype {
    type: string
    sql: ${TABLE}."STEP_3_LEGAL_REVIEW_DATA_SEVERANCETYPE" ;;
  }

  dimension_group: step_3_legal_review_deleted {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_3_LEGAL_REVIEW_DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: step_3_legal_review_owner {
    type: string
    sql: ${TABLE}."STEP_3_LEGAL_REVIEW_OWNER" ;;
  }

  dimension: step_3_legal_review_status {
    type: string
    sql: ${TABLE}."STEP_3_LEGAL_REVIEW_STATUS" ;;
  }

  dimension_group: step_3_legal_review_updated {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_3_LEGAL_REVIEW_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_4_resignation_confirmed {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_4_RESIGNATION_CONFIRMED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_4_resignation_created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_4_RESIGNATION_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_4_resignation_deleted {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_4_RESIGNATION_DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: step_4_resignation_owner {
    type: string
    sql: ${TABLE}."STEP_4_RESIGNATION_OWNER" ;;
  }

  dimension: step_4_resignation_status {
    type: string
    sql: ${TABLE}."STEP_4_RESIGNATION_STATUS" ;;
  }

  dimension_group: step_4_resignation_updated {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_4_RESIGNATION_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_5_end_details_confirmed {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_5_END_DETAILS_CONFIRMED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_5_end_details_created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_5_END_DETAILS_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: step_5_end_details_data_endingtype {
    type: string
    sql: ${TABLE}."STEP_5_END_DETAILS_DATA_ENDINGTYPE" ;;
  }

  dimension: step_5_end_details_data_finalinvoicetype {
    type: string
    sql: ${TABLE}."STEP_5_END_DETAILS_DATA_FINALINVOICETYPE" ;;
  }

  dimension_group: step_5_end_details_deleted {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_5_END_DETAILS_DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: step_5_end_details_owner {
    type: string
    sql: ${TABLE}."STEP_5_END_DETAILS_OWNER" ;;
  }

  dimension: step_5_end_details_status {
    type: string
    sql: ${TABLE}."STEP_5_END_DETAILS_STATUS" ;;
  }

  dimension_group: step_5_end_details_updated {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_5_END_DETAILS_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_6_offboarding_payments_confirmed {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_6_OFFBOARDING_PAYMENTS_CONFIRMED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_6_offboarding_payments_created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_6_OFFBOARDING_PAYMENTS_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: step_6_offboarding_payments_data_ptotimeoffdaysused {
    type: number
    sql: ${TABLE}."STEP_6_OFFBOARDING_PAYMENTS_DATA_PTOTIMEOFFDAYSUSED" ;;
  }

  dimension: step_6_offboarding_payments_data_severanceamount {
    type: number
    sql: ${TABLE}."STEP_6_OFFBOARDING_PAYMENTS_DATA_SEVERANCEAMOUNT" ;;
  }

  dimension: step_6_offboarding_payments_data_severanceconfirmation {
    type: string
    sql: ${TABLE}."STEP_6_OFFBOARDING_PAYMENTS_DATA_SEVERANCECONFIRMATION" ;;
  }

  dimension: step_6_offboarding_payments_data_severancestate {
    type: string
    sql: ${TABLE}."STEP_6_OFFBOARDING_PAYMENTS_DATA_SEVERANCESTATE" ;;
  }

  dimension_group: step_6_offboarding_payments_deleted {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_6_OFFBOARDING_PAYMENTS_DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: step_6_offboarding_payments_owner {
    type: string
    sql: ${TABLE}."STEP_6_OFFBOARDING_PAYMENTS_OWNER" ;;
  }

  dimension: step_6_offboarding_payments_status {
    type: string
    sql: ${TABLE}."STEP_6_OFFBOARDING_PAYMENTS_STATUS" ;;
  }

  dimension_group: step_6_offboarding_payments_updated {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_6_OFFBOARDING_PAYMENTS_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_7_documents_confirmed {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_7_DOCUMENTS_CONFIRMED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_7_documents_created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_7_DOCUMENTS_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_7_documents_deleted {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_7_DOCUMENTS_DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: step_7_documents_owner {
    type: string
    sql: ${TABLE}."STEP_7_DOCUMENTS_OWNER" ;;
  }

  dimension: step_7_documents_status {
    type: string
    sql: ${TABLE}."STEP_7_DOCUMENTS_STATUS" ;;
  }

  dimension_group: step_7_documents_updated {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_7_DOCUMENTS_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: step_7_documents_data_isemployeeinformed {
    type: string
    sql: ${TABLE}."STEP_7_DOCUMENTS_DATA_ISEMPLOYEEINFORMED" ;;
  }

  dimension_group: step_8_unenrollment_confirmed {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_8_UNENROLLMENT_CONFIRMED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_8_unenrollment_created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_8_UNENROLLMENT_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_8_unenrollment_deleted {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_8_UNENROLLMENT_DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: step_8_unenrollment_owner {
    type: string
    sql: ${TABLE}."STEP_8_UNENROLLMENT_OWNER" ;;
  }

  dimension: step_8_unenrollment_status {
    type: string
    sql: ${TABLE}."STEP_8_UNENROLLMENT_STATUS" ;;
  }

  dimension_group: step_8_unenrollment_updated {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_8_UNENROLLMENT_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_9_offcycle_invoice_confirmed {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_9_OFFCYCLE_INVOICE_CONFIRMED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_9_offcycle_invoice_created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_9_OFFCYCLE_INVOICE_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_9_offcycle_invoice_deleted {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_9_OFFCYCLE_INVOICE_DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: step_9_offcycle_invoice_owner {
    type: string
    sql: ${TABLE}."STEP_9_OFFCYCLE_INVOICE_OWNER" ;;
  }

  dimension: step_9_offcycle_invoice_status {
    type: string
    sql: ${TABLE}."STEP_9_OFFCYCLE_INVOICE_STATUS" ;;
  }

  dimension_group: step_9_offcycle_invoice_updated {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STEP_9_OFFCYCLE_INVOICE_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: termination_notes {
    type: string
    sql: ${TABLE}."TERMINATION_NOTES" ;;
  }

  dimension: hours_to_unenrollment_confirmed {
    type: number
    sql: ${TABLE}."HOURS_TO_UNENROLLMENT_CONFIRMED" ;;
    value_format_name: duration_hours
    description: "Total time from request to unenrollment being confirmed (from step 0 to 8)."
  }

  dimension: employee_experience_processing_time_hours {
    type: number
    sql: ${TABLE}."EMPLOYEE_EXPERIENCE_PROCESSING_TIME_HOURS" ;;
    value_format_name: duration_hours
    description: "Time in hours of processing time by HRX team. It includes steps: 1,5,6,7,8."
  }

  dimension: employee_experience_processing_time_business_hours {
    type: number
    sql: ${TABLE}."EMPLOYEE_EXPERIENCE_PROCESSING_TIME_BUSINESS_HOURS" ;;
    value_format_name: duration_hours
    description: "Time in business hours (excluding weekends) of processing time by HRX team. It includes steps: EX review, end details, offboarding payments, doucuments, unenrollment."
  }

  dimension: last_confirmed_step {
    type: string
    sql: ${TABLE}."LAST_CONFIRMED_STEP" ;;
  }

  dimension: current_active_step {
    type: string
    sql: ${TABLE}."CURRENT_ACTIVE_STEP" ;;
  }

  dimension_group: last_confirmed_step_confirmed_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."LAST_CONFIRMED_STEP_CONFIRMED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: active_step_documents_duration_business_days {
    type: number
    sql: ${TABLE}."ACTIVE_STEP_DOCUMENTS_DURATION_BUSINESS_DAYS" ;;
    value_format_name: duration_days
  }

  # Custom dimensions

  dimension: is_aged_or_expired {
    type: yesno
    group_label: "HRX dimensions"
    sql: ${eor_terminations.status} in ('PROCESSING', 'AWAITING_TRIAGE', 'AWAITING_PROCESSING') and (${active_step_documents_duration_business_days} > 10 or ${eor_terminations.days_since_created} > 14) ;;
  }

    dimension: aged_or_expired_category {
    type: string
    group_label: "HRX dimensions"
    sql: case
            when ${eor_terminations.status} in ('PROCESSING', 'AWAITING_TRIAGE', 'AWAITING_PROCESSING') and ${active_step_documents_duration_business_days} > 10 then 'Documents being processed longer than 10 b-days.'
            when ${eor_terminations.status} in ('PROCESSING', 'AWAITING_TRIAGE', 'AWAITING_PROCESSING') and ${eor_terminations.days_since_created} > 14 then 'Requested over 14 days ago.'
         end ;;
  }

  dimension: eor_termination_link {
    type: string
    sql: concat('https://admin.deel.network/eor/termination/',${eor_termination_id});;
  }

  dimension: CSM_Input{
    type: string
    sql:
    case
        when ${step_1_ex_review_data_iscsminputrequired} is null then 'Blank'
        when ${step_1_ex_review_data_iscsminputrequired} = 'false' then 'Not needed'
        when ${step_1_ex_review_data_iscsminputrequired} = 'true' and ${step_2_csm_review_status} != 'COMPLETED' then 'Needed'
        when ${step_1_ex_review_data_iscsminputrequired} = 'true' and ${step_2_csm_review_status} = 'COMPLETED' then 'Done'
    end;;
  }

  dimension: Legal_Input{
    type: string
    sql:
    case
        when ${step_1_ex_review_data_islegalinputrequired} is null then 'Blank'
        when ${step_1_ex_review_data_islegalinputrequired} = 'false' then 'Not needed'
        when ${step_1_ex_review_data_islegalinputrequired} = 'true' and ${step_3_legal_review_status} != 'COMPLETED' then 'Needed'
        when ${step_1_ex_review_data_islegalinputrequired} = 'true' and ${step_3_legal_review_status} = 'COMPLETED' then 'Done'
    end;;
  }

  dimension: Document_status{
    type: string
    sql:
    case
        when ${step_7_documents_status} = 'COMPLETED' then 'Confirmed'
        when ${step_7_documents_status} != 'COMPLETED' then 'Not Confirmed'
    end;;
  }

  dimension: Holidays_taken{
    type: string
    sql:
    case
        when ${step_6_offboarding_payments_status} = 'COMPLETED' then ${step_6_offboarding_payments_data_ptotimeoffdaysused}::varchar
        when ${step_6_offboarding_payments_status} != 'COMPLETED' then 'Not Confirmed'
    end;;
  }

  dimension: Confirmed_severance_amount{
    type: string
    sql:
    case
        when ${step_6_offboarding_payments_status} != 'COMPLETED' then 'Not confirmed' -- have to check if > '0' is actually doing this as a string
        when ${step_6_offboarding_payments_status} = 'COMPLETED' and ${step_6_offboarding_payments_data_severanceamount}::varchar is not null and ${step_6_offboarding_payments_data_severanceconfirmation} = 'true' then ${step_6_offboarding_payments_data_severanceamount}::varchar
        when ${step_6_offboarding_payments_status} = 'COMPLETED' and ${step_6_offboarding_payments_data_severanceamount}::varchar is null and ${step_5_end_details_data_endingtype} = 'NORMAL' and ${step_6_offboarding_payments_data_severancestate} = 'TBD' and ${step_3_legal_review_data_severancetype} = 'CASH' then ${step_3_legal_review_data_severanceamount}::varchar
        when ${step_6_offboarding_payments_status} = 'COMPLETED' and ${step_6_offboarding_payments_data_severanceamount}::varchar is null and ${step_5_end_details_data_endingtype} = 'RESIGNATION' and ${step_6_offboarding_payments_data_severancestate} = 'TBD' and ${step_0_request_data_severancetype} = 'CASH' then ${step_0_request_data_severanceamount}::varchar
        else 'Not confirmed'
    end;;
  }

  dimension: Confirmed_severance_time{
    type: string
    sql:
    case
        when ${step_6_offboarding_payments_status} != 'COMPLETED' then 'Not confirmed'
        when ${step_6_offboarding_payments_status} = 'COMPLETED' and ${step_6_offboarding_payments_data_severanceamount}::varchar IS NULL AND ${step_5_end_details_data_endingtype} = 'NORMAL' AND ${step_6_offboarding_payments_data_severancestate} = 'TBD' and ${step_3_legal_review_data_severancetype} != 'CASH' and ${step_3_legal_review_data_severancetype} IS NOT NULL then concat(${step_3_legal_review_data_severanceamount}::varchar,' ',${step_3_legal_review_data_severancetype})
        when ${step_6_offboarding_payments_status} = 'COMPLETED' and ${step_6_offboarding_payments_data_severanceamount}::varchar IS NULL AND ${step_5_end_details_data_endingtype} = 'RESIGNATION' AND ${step_6_offboarding_payments_data_severancestate} = 'TBD' and ${step_0_request_data_severancetype} != 'CASH' and ${step_0_request_data_severancetype} is not null then concat(${step_0_request_data_severanceamount}::varchar,' ',${step_0_request_data_severancetype})
        else 'Not confirmed'
    end;;
  }

  dimension: Unenrollment_status{
    type: string
    sql:
    case
        when ${step_8_unenrollment_status} = 'COMPLETED' then 'Done'
        when ${step_8_unenrollment_status} != 'COMPLETED' then 'Not done'
    end;;
  }

  dimension: Final_payroll_type{
    type: string
    sql:
    case
        when ${step_5_end_details_status} = 'COMPLETED' then ${step_5_end_details_data_finalinvoicetype}
        when ${step_5_end_details_status} != 'COMPLETED' then 'Not confirmed'
    end;;
  }

  dimension: Fees_and_adjustments_or_offcycle_invoice_status{
    type: string
    sql:
    case
        when ${step_5_end_details_data_finalinvoicetype} = 'PAYROLL' and ${step_10_fee_and_adjustments_status} = 'COMPLETED' then 'Confirmed'
        when ${step_5_end_details_data_finalinvoicetype} = 'PAYROLL' and ${step_10_fee_and_adjustments_status} != 'COMPLETED' then 'Not confirmed'
        when ${step_5_end_details_data_finalinvoicetype} = 'OFFCYCLE' and ${step_10_fee_and_adjustments_status} = 'COMPLETED' then 'Confirmed'
        when ${step_5_end_details_data_finalinvoicetype} = 'OFFCYCLE' and ${step_10_fee_and_adjustments_status} != 'COMPLETED' then 'Not confirmed'
    end;;
  }

  dimension: Deposit_refund{
    type: string
    sql:
    case
        when ${step_11_deposit_refund_status} = 'COMPLETED' then 'Confirmed'
        when ${step_11_deposit_refund_status} != 'COMPLETED' then 'Not confirmed'
    end;;
  }

  dimension: Employee_notified_by_client{
    type: string
    sql:
    case
        when ${step_5_end_details_data_endingtype} = 'RESIGNATION' then 'NA'
        when ${step_5_end_details_data_endingtype} = 'NORMAL' and ${step_7_documents_data_isemployeeinformed} = 'true' then 'Yes'
        when ${step_5_end_details_data_endingtype} = 'NORMAL' and ${step_7_documents_data_isemployeeinformed} != 'true' then 'No'
        when ${step_5_end_details_data_endingtype} = 'NORMAL' and ${step_7_documents_data_isemployeeinformed} is null then 'No'
    end;;
  }

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_last_confirmed_step_confirmed_at {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${last_confirmed_step_confirmed_at_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${last_confirmed_step_confirmed_at_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${last_confirmed_step_confirmed_at_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${last_confirmed_step_confirmed_at_quarter}
    END ;;
  }

  dimension: dynamic_timeframe_step_1_ex_review_confirmed {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${step_1_ex_review_confirmed_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${step_1_ex_review_confirmed_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${step_1_ex_review_confirmed_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${step_1_ex_review_confirmed_quarter}
    END ;;
  }

  dimension: dynamic_timeframe_step_2_csm_review_confirmed {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${step_2_csm_review_confirmed_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${step_2_csm_review_confirmed_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${step_2_csm_review_confirmed_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${step_2_csm_review_confirmed_quarter}
    END ;;
  }

  dimension: dynamic_timeframe_step_3_legal_review_confirmed {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${step_3_legal_review_confirmed_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${step_3_legal_review_confirmed_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${step_3_legal_review_confirmed_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${step_3_legal_review_confirmed_quarter}
    END ;;
  }

  dimension: dynamic_timeframe_step_5_end_details_confirmed {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${step_5_end_details_confirmed_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${step_5_end_details_confirmed_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${step_5_end_details_confirmed_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${step_5_end_details_confirmed_quarter}
    END ;;
  }

  dimension: dynamic_timeframe_step_6_offboarding_payments_confirmed {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${step_6_offboarding_payments_confirmed_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${step_6_offboarding_payments_confirmed_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${step_6_offboarding_payments_confirmed_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${step_6_offboarding_payments_confirmed_quarter}
    END ;;
  }

  dimension: dynamic_timeframe_step_7_documents_confirmed {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${step_7_documents_confirmed_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${step_7_documents_confirmed_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${step_7_documents_confirmed_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${step_7_documents_confirmed_quarter}
    END ;;
  }

  dimension: dynamic_timeframe_step_8_unenrollment_confirmed {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${step_8_unenrollment_confirmed_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${step_8_unenrollment_confirmed_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${step_8_unenrollment_confirmed_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${step_8_unenrollment_confirmed_quarter}
    END ;;
  }

  dimension: dynamic_timeframe_step_9_offcycle_invoice_confirmed {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${step_9_offcycle_invoice_confirmed_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${step_9_offcycle_invoice_confirmed_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${step_9_offcycle_invoice_confirmed_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${step_9_offcycle_invoice_confirmed_quarter}
    END ;;
  }

  dimension: dynamic_timeframe_step_10_fee_and_adjustments_confirmed {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${step_10_fee_and_adjustments_confirmed_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${step_10_fee_and_adjustments_confirmed_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${step_10_fee_and_adjustments_confirmed_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${step_10_fee_and_adjustments_confirmed_quarter}
    END ;;
  }

  dimension: dynamic_timeframe_step_11_deposit_refund_confirmed {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${step_11_deposit_refund_confirmed_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${step_11_deposit_refund_confirmed_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${step_11_deposit_refund_confirmed_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${step_11_deposit_refund_confirmed_quarter}
    END ;;
  }



  measure: Holidays_per_EA{
    type: max
    sql:
    case
        when ${eor_sow.holidays} is not null and ${eor_sow.is_last_amendment} = 'Yes' then ${eor_sow.holidays}
        when ${eor_sow.holidays} is null then ${eor_country_data.min_holiday}
    end;;
  }

  dimension: is_reason_addressable {
    type: yesno
    sql: iff(${TABLE}."STEP_0_REQUEST_DATA_REASON" = 'NO_LONGER_WISH_TO_WORK_WITH_DEEL', true, false) ;;
  }

# SLA flags

  dimension: is_termination_general_duration_sla_breached {
    type: yesno
    group_label: "HRX dimensions"
    label: "Is total termination duration SLA breached (10d)?"
    sql: case when ${eor_terminations.termination_type} = 'TERMINATION' and ${hours_to_unenrollment_confirmed} > 10 * 24 then true else false end ;;
    description: "Dimension created for HRX purposes (HRX Performance dashboard). Flag indicates which termination breached resolution SLA (10d)."
  }

  dimension: is_termination_ex_duration_sla_breached {
    type: yesno
    group_label: "HRX dimensions"
    label: "Is termination HRX processing time SLA breached (72h)?"
    sql: case when ${eor_terminations.termination_type} = 'TERMINATION' and ${employee_experience_processing_time_hours} > 72 then true else false end ;;
    description: "Dimension created for HRX purposes (HRX Performance dashboard). Flag indicates which termination breached HRX processing time SLA (72h)."
  }

  dimension: is_resignation_general_duration_sla_breached {
    type: yesno
    group_label: "HRX dimensions"
    label: "Is total resignation duration SLA breached (5d)?"
    sql: case when ${eor_terminations.termination_type} = 'RESIGNATION' and ${hours_to_unenrollment_confirmed} > 5 * 24 then true else false end ;;
    description: "Dimension created for HRX purposes (HRX Performance dashboard). Flag indicates which resignation breached resolution SLA (5d)."
  }

  dimension: is_resignation_ex_duration_sla_breached {
    type: yesno
    group_label: "HRX dimensions"
    label: "Is resignation HRX processing time SLA breached (48h)?"
    sql: case when ${eor_terminations.termination_type} = 'RESIGNATION' and ${employee_experience_processing_time_hours} > 48 then true else false end ;;
    description: "Dimension created for HRX purposes (HRX Performance dashboard). Flag indicates which resignation breached HRX processing time SLA (48h)."
  }

 # SLA flags excluding weekends

  dimension: is_termination_ex_duration_excluding_weekends_sla_breached {
    type: yesno
    group_label: "HRX dimensions"
    label: "Is termination HRX processing time (excluding weekends) SLA breached (72h)?"
    sql: case when ${eor_terminations.termination_type} = 'TERMINATION' and ${employee_experience_processing_time_business_hours} > 72 then true else false end ;;
    description: "Dimension created for HRX purposes (HRX Performance dashboard). Flag indicates which termination breached HRX processing time SLA (72h) - weekends excluded."
  }

  dimension: is_resignation_ex_duration_excluding_weekends_sla_breached {
    type: yesno
    group_label: "HRX dimensions"
    label: "Is resignation HRX processing time (excluding weekends) SLA breached (48h)?"
    sql: case when ${eor_terminations.termination_type} = 'RESIGNATION' and ${employee_experience_processing_time_business_hours} > 48 then true else false end ;;
    description: "Dimension created for HRX purposes (HRX Performance dashboard). Flag indicates which resignation breached HRX processing time SLA (48h) - weekends excluded."
  }

# MEASURES

  measure: count {
    type: count_distinct
    sql: ${eor_termination_id} ;;
    drill_fields: [detail*]
    link: {label: "Deel actionable - HRX Daily Tasks - detailed list"  url: "{{ offboarding_hrx_performance._link }}&sorts=eor_termination_steps.employee_experience_processing_time_business_hours+desc"}
    link: {label: "Deel actionable - HRX Daily Tasks - Aged / Expired"  url: "{{ offboarding_hrx_performance_aged._link }}&sorts=eor_terminations.days_since_created+desc"}
  }

  measure: count_terminations {
    type: count_distinct
    sql: ${eor_termination_id} ;;
    filters: [eor_terminations.termination_type: "TERMINATION"]
    drill_fields: [detail*]
  }

  measure: count_resignations {
    type: count_distinct
    sql: ${eor_termination_id} ;;
    filters: [eor_terminations.termination_type: "RESIGNATION"]
    drill_fields: [detail*]
  }


#HRX SLA measures

  measure: count_termination_general_duration_sla_breached {
    type: count_distinct
    group_label: "HRX measures"
    label: "Count terminations with general SLA breached (10d)"
    sql: ${eor_termination_id} ;;
    filters: [is_termination_general_duration_sla_breached: "Yes"]
    drill_fields: [detail*]
  }

  measure: count_termination_ex_duration_sla_breached {
    type: count_distinct
    group_label: "HRX measures"
    label: "Count terminations with HRX processing time SLA breached (72h)"
    sql: ${eor_termination_id} ;;
    filters: [is_termination_ex_duration_sla_breached: "Yes"]
    drill_fields: [detail*]
  }

  measure: count_resignation_general_duration_sla_breached {
    type: count_distinct
    group_label: "HRX measures"
    label: "Count resignations with general SLA breached (5d)"
    sql: ${eor_termination_id} ;;
    filters: [is_resignation_general_duration_sla_breached: "Yes"]
    drill_fields: [detail*]
  }

  measure: count_resignation_ex_duration_sla_breached {
    type: count_distinct
    group_label: "HRX measures"
    label: "Count resignations with HRX processing time SLA breached (48h)"
    sql: ${eor_termination_id} ;;
    filters: [is_resignation_ex_duration_sla_breached: "Yes"]
    drill_fields: [detail*]
  }

  measure: pct_termination_general_duration_sla_breached {
    type: number
    group_label: "HRX measures"
    label: "% terminations with general SLA breached (10d)"
    sql: ${count_termination_general_duration_sla_breached} / nullif(${count_terminations}, 0) ;;
    drill_fields: [detail*]
    value_format: "0.0%"
    description: "Measure created for HRX purposes (HRX Performance dashboard). Percentage of terminations with general SLA breached (10d)."
  }

  measure: pct_termination_ex_duration_sla_breached {
    type: number
    group_label: "HRX measures"
    label: "% terminations with HRX processing time SLA breached (72h)"
    sql: ${count_termination_ex_duration_sla_breached} / nullif(${count_terminations}, 0) ;;
    drill_fields: [detail*]
    value_format: "0.0%"
    description: "Measure created for HRX purposes (HRX Performance dashboard). Percentage of terminations with HRX processing time SLA breached (72h)."
  }

  measure: pct_resignation_general_duration_sla_breached {
    type: number
    group_label: "HRX measures"
    label: "% resignations with general SLA breached (5d)"
    sql: ${count_resignation_general_duration_sla_breached} / nullif(${count_resignations}, 0) ;;
    drill_fields: [detail*]
    value_format: "0.0%"
    description: "Measure created for HRX purposes (HRX Performance dashboard). Percentage of resignations with general SLA breached (5d)."
  }

  measure: pct_resignation_ex_duration_sla_breached {
    type: number
    group_label: "HRX measures"
    label: "% resignations with HRX processing time SLA breached (48h)"
    sql: ${count_resignation_ex_duration_sla_breached} / nullif(${count_resignations}, 0) ;;
    drill_fields: [detail*]
    value_format: "0.0%"
    description: "Measure created for HRX purposes (HRX Performance dashboard). Percentage of resignations with HRX processing time SLA breached (48h)."
  }

#PROCESSING TIME MEASURES - GENERAL

  measure: avg_days_to_unenrollment_confirmed {
    type: average
    label: "Avg days to unenrollment is completed."
    group_label: "Processing times - general"
    value_format_name: duration_days
    sql: ${hours_to_unenrollment_confirmed} / 24 ;;
    drill_fields: [detail*]
  }

  measure: median_days_to_unenrollment_confirmed {
    type: number
    label: "Median days to unenrollment is completed."
    group_label: "Processing times - general"
    value_format_name: duration_days
    sql: median(${hours_to_unenrollment_confirmed} / 24) ;;
    drill_fields: [detail*]
  }

  measure: median_days_to_unenrollment_confirmed_terminations {
    type: number
    label: "Median days to termination (unenrollment) is completed."
    group_label: "Processing times - general"
    value_format_name: duration_days
    sql: median(case when ${eor_terminations.termination_type} = 'TERMINATION' then ${hours_to_unenrollment_confirmed} end / 24) ;;
    drill_fields: [detail*]
  }

  measure: median_days_to_unenrollment_confirmed_resignations {
    type: number
    label: "Median days to resignation (unenrollment) is completed."
    group_label: "Processing times - general"
    value_format_name: duration_days
    sql: median(case when ${eor_terminations.termination_type} = 'RESIGNATION' then ${hours_to_unenrollment_confirmed} end / 24) ;;
    drill_fields: [detail*]
  }

  measure: avg_employee_experience_processing_time_days {
    type: average
    label: "AVG days of offboarding processing by HRX team"
    group_label: "Processing times - general"
    value_format_name: duration_days
    sql: ${employee_experience_processing_time_hours} / 24 ;;
    drill_fields: [detail*]
  }

  measure: median_employee_experience_processing_time_days {
    type: number
    label: "Median days of offboarding processing by HRX team"
    group_label: "Processing times - general"
    value_format_name: duration_days
    sql: median(${employee_experience_processing_time_hours} / 24);;
    drill_fields: [detail*]
  }

  measure: avg_employee_experience_processing_time_business_days {
    type: average
    label: "Avg business days (excluding weekends) of offboarding processing by HRX team"
    group_label: "Processing times - general"
    value_format_name: duration_days
    sql: ${employee_experience_processing_time_business_hours} / 24 ;;
    drill_fields: [detail*]
  }

  measure: median_employee_experience_processing_time_business_days {
    type: number
    label: "Median business days (excluding weekends) of offboarding processing by HRX team"
    group_label: "Processing times - general"
    value_format_name: duration_days
    sql: median(${employee_experience_processing_time_business_hours} / 24);;
    drill_fields: [detail*]
  }

  measure: median_employee_experience_processing_time_days_terminations {
    type: number
    label: "Median days of termination (unenrollment) processing by HRX team"
    group_label: "Processing times - general"
    value_format_name: duration_days
    sql: median(case when ${eor_terminations.termination_type} = 'TERMINATION' then ${employee_experience_processing_time_hours} end / 24);;
    drill_fields: [detail*]
  }

  measure: median_employee_experience_processing_time_days_resignations {
    type: number
    label: "Median days of resignation (unenrollment) processing by HRX team"
    group_label: "Processing times - general"
    value_format_name: duration_days
    sql: median(case when ${eor_terminations.termination_type} = 'RESIGNATION' then ${employee_experience_processing_time_hours} end / 24);;
    drill_fields: [detail*]
  }

#PROCESSING TIME MEASURES - STEPS

  measure: avg_hours_to_complete_step_1_ex_review {
    type: average
    label: "Avg hours to step 1 HRX review is completed"
    group_label: "Processing times - steps"
    value_format_name: duration_hours
    sql: case when ${step_0_request_created_date} > to_date('2022-03-22') then ${TABLE}."HOURS_TO_COMPLETE_STEP_1" end ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_2_csm_review {
    type: average
    label: "Avg hours to step 2 CSM review is completed"
    group_label: "Processing times - steps"
    value_format_name: duration_hours
    sql: case when ${step_0_request_created_date} > to_date('2022-03-22') then ${TABLE}."HOURS_TO_COMPLETE_STEP_2" end ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_3_legal_review {
    type: average
    label: "Avg hours to step 3 legal review is completed"
    group_label: "Processing times - steps"
    value_format_name: duration_hours
    sql: case when ${step_0_request_created_date} > to_date('2022-03-22') then ${TABLE}."HOURS_TO_COMPLETE_STEP_3" end ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_5_end_details {
    type: average
    label: "Avg hours to step 5 legal review is completed"
    group_label: "Processing times - steps"
    value_format_name: duration_hours
    sql: case when ${step_0_request_created_date} > to_date('2022-03-22') then ${TABLE}."HOURS_TO_COMPLETE_STEP_5" end ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_6_offboarding_payments {
    type: average
    label: "Avg hours to step 6 offboarding payments is completed"
    group_label: "Processing times - steps"
    value_format_name: duration_hours
    sql: case when ${step_0_request_created_date} > to_date('2022-03-22') then ${TABLE}."HOURS_TO_COMPLETE_STEP_6" end ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_7_documents {
    type: average
    label: "Avg hours to step 7 documents is completed"
    group_label: "Processing times - steps"
    value_format_name: duration_hours
    sql: case when ${step_0_request_created_date} > to_date('2022-03-22') then ${TABLE}."HOURS_TO_COMPLETE_STEP_7" end ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_8_unenrollment {
    type: average
    label: "Avg hours to step 8 unenrollment is completed"
    group_label: "Processing times - steps"
    value_format_name: duration_hours
    sql: case when ${step_0_request_created_date} > to_date('2022-03-22') then ${TABLE}."HOURS_TO_COMPLETE_STEP_8" end ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_9_offcycle_invoice {
    type: average
    label: "Avg hours to step 9 offcycle invoice is completed"
    group_label: "Processing times - steps"
    value_format_name: duration_hours
    sql: case when ${step_0_request_created_date} > to_date('2022-03-22') then ${TABLE}."HOURS_TO_COMPLETE_STEP_9" end ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_10_fee_and_adjustments {
    type: average
    label: "Avg hours to step 10 fee and adjustments is completed"
    group_label: "Processing times - steps"
    value_format_name: duration_hours
    sql: case when ${step_0_request_created_date} > to_date('2022-03-22') then ${TABLE}."HOURS_TO_COMPLETE_STEP_10" end ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_complete_step_11_deposit_refund {
    type: average
    label: "Avg hours to step 11 deposit refund is completed"
    group_label: "Processing times - steps"
    value_format_name: duration_hours
    sql: case when ${step_0_request_created_date} > to_date('2022-03-22') then ${TABLE}."HOURS_TO_COMPLETE_STEP_11" end ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_offboarding_processing_time{
    type: average
    label: "Avg hours of offboarding process - ongoing or completed"
    group_label: "Processing times - steps"
    value_format_name: duration_hours
    sql: case when ${step_0_request_created_date} > to_date('2022-03-22') then
            coalesce(${TABLE}."HOURS_TO_COMPLETE_STEP_1", 0)
          + coalesce(${TABLE}."HOURS_TO_COMPLETE_STEP_2", 0)
          + coalesce(${TABLE}."HOURS_TO_COMPLETE_STEP_3", 0)
          + coalesce(${TABLE}."HOURS_TO_COMPLETE_STEP_5", 0)
          + coalesce(${TABLE}."HOURS_TO_COMPLETE_STEP_6", 0)
          + coalesce(${TABLE}."HOURS_TO_COMPLETE_STEP_7", 0)
          + coalesce(${TABLE}."HOURS_TO_COMPLETE_STEP_8", 0)
          + coalesce(${TABLE}."HOURS_TO_COMPLETE_STEP_9", 0)
          + coalesce(${TABLE}."HOURS_TO_COMPLETE_STEP_10", 0)
          + coalesce(${TABLE}."HOURS_TO_COMPLETE_STEP_11", 0) end;;
    drill_fields: [detail*]
  }

  measure: avg_days_offboarding_processing_time{
    type: average
    label: "Avg days of offboarding process - ongoing or completed"
    group_label: "Processing times - steps"
    value_format_name: duration_days
    sql: case when ${step_0_request_created_date} > to_date('2022-03-22') then
            (coalesce(${TABLE}."HOURS_TO_COMPLETE_STEP_1", 0)
          + coalesce(${TABLE}."HOURS_TO_COMPLETE_STEP_2", 0)
          + coalesce(${TABLE}."HOURS_TO_COMPLETE_STEP_3", 0)
          + coalesce(${TABLE}."HOURS_TO_COMPLETE_STEP_5", 0)
          + coalesce(${TABLE}."HOURS_TO_COMPLETE_STEP_6", 0)
          + coalesce(${TABLE}."HOURS_TO_COMPLETE_STEP_7", 0)
          + coalesce(${TABLE}."HOURS_TO_COMPLETE_STEP_8", 0)
          + coalesce(${TABLE}."HOURS_TO_COMPLETE_STEP_9", 0)
          + coalesce(${TABLE}."HOURS_TO_COMPLETE_STEP_10", 0)
          + coalesce(${TABLE}."HOURS_TO_COMPLETE_STEP_11", 0)) / 24 end;;
    drill_fields: [detail*]
  }

##########################################################
#     DUMMY MEASURES - FOR DIFFERENT DRILL DOWN SETS     #
##########################################################

# Daily Tasks dashboard

  measure: offboarding_hrx_performance {
    drill_fields: [detail*]
    hidden:yes
    sql: 1=1 ;;
  }

    measure: offboarding_hrx_performance_aged {
    drill_fields: [detail*, eor_terminations.days_since_created, aged_or_expired_category]
    hidden:yes
    sql: 1=1 ;;
  }

###############
#    SETS     #
###############

  set: detail {
    fields: [
      contract.admin_dash_link,
      eor_terminations.offboarding_admin_link,
      eor_contracts_base.employee_legal_name,
      eor_terminations.status,
      eor_terminations.termination_type,
      eor_termination_steps.step_0_request_data_reason,
      country.country,
      organization.company_name,
      organization.csm,
      eor_terminations.updated_time,
      step_0_request_confirmed_time,
      step_1_ex_review_confirmed_time,
      step_2_csm_review_confirmed_time,
      step_3_legal_review_confirmed_time,
      step_5_end_details_confirmed_time,
      step_6_offboarding_payments_confirmed_time,
      step_7_documents_confirmed_time,
      step_8_unenrollment_confirmed_time,
      step_9_offcycle_invoice_confirmed_time,
      step_10_fee_and_adjustments_confirmed_time,
      step_11_deposit_refund_confirmed_time,
      hours_to_unenrollment_confirmed,
      employee_experience_processing_time_business_hours
    ]
  }
}
