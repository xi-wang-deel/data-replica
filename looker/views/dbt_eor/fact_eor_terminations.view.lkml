view: fact_eor_terminations {
  sql_table_name: "DBT_EOR"."FACT_EOR_TERMINATIONS"
    ;;

  dimension_group: client_desired_end {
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
    sql: CAST(${TABLE}."CLIENT_DESIRED_END_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: created {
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: deleted {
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
    sql: CAST(${TABLE}."DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: end_date {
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
    sql: CAST(${TABLE}."END_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: ex_assignee_id {
    type: number
    sql: ${TABLE}."EX_ASSIGNEE_ID" ;;
  }

  dimension: final_invoice_type {
    type: string
    sql: ${TABLE}."FINAL_INVOICE_TYPE" ;;
  }

  dimension: legal_fee_amount {
    type: number
    sql: ${TABLE}."LEGAL_FEE_AMOUNT" ;;
  }

  dimension: legal_fee_state {
    type: string
    sql: ${TABLE}."LEGAL_FEE_STATE" ;;
  }

  dimension: pto_amount {
    type: number
    sql: ${TABLE}."PTO_AMOUNT" ;;
  }

  dimension: pto_state {
    type: string
    sql: ${TABLE}."PTO_STATE" ;;
  }

  dimension: requester_id {
    type: number
    sql: ${TABLE}."REQUESTER_ID" ;;
  }

  dimension: severance_amount {
    type: number
    sql: ${TABLE}."SEVERANCE_AMOUNT" ;;
  }

  dimension: severance_state {
    type: string
    sql: ${TABLE}."SEVERANCE_STATE" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: tags {
    type: string
    sql: ${TABLE}."TAGS" ;;
  }

  dimension: termination_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."TERMINATION_ID" ;;
  }

  dimension: termination_type {
    type: string
    sql: ${TABLE}."TERMINATION_TYPE" ;;
  }

  dimension: ex_assignee_email {
    type: string
    sql: ${TABLE}."EX_ASSIGNEE_EMAIL" ;;
  }

  dimension_group: updated {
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: step_0_request_confirmed_at {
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

  dimension_group: step_1_ex_review_confirmed_at {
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

  dimension_group: step_2_csm_review_confirmed_at {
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

  dimension_group: step_3_legal_review_confirmed_at {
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

  dimension_group: step_4_resignation_confirmed_at {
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

  dimension_group: step_5_end_details_confirmed_at {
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

  dimension_group: step_6_offboarding_payments_confirmed_at {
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

  dimension_group: step_7_documents_confirmed_at {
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

  dimension_group: step_8_unenrollment_confirmed_at {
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

  dimension_group: step_9_offcycle_invoice_confirmed_at {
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

  dimension_group: step_10_fee_and_adjustments_confirmed_at {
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

  dimension_group: step_11_deposit_refund_confirmed_at {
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

  dimension: hours_to_unenrollment_confirmed {
    type: number
    sql: ${TABLE}."HOURS_TO_UNENROLLMENT_CONFIRMED" ;;
  }

  dimension: days_since_last_termination_update {
    type: number
    sql: datediff(hour, ${updated_time}, current_timestamp()) / 24 ;;
    description: "Days since the last termination update."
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

  dimension: dynamic_timeframe_step_8_unenrollment_confirmed {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${step_8_unenrollment_confirmed_at_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${step_8_unenrollment_confirmed_at_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${step_8_unenrollment_confirmed_at_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${step_8_unenrollment_confirmed_at_quarter}
    END ;;
  }

############
#---SETS---#
############

  set: detail {
    fields: [
      eor_contract_id,
      status,
      days_since_last_termination_update,
      updated_time,
      fact_contracts.admin_dash_link
    ]
  }

################
#---MEASURES---#
################

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: avg_days_since_last_termination_update {
    type: average
    label: "Avg days since the last termination update"
    value_format: "0.00"
    sql: ${days_since_last_termination_update} ;;
    drill_fields: [detail*]
  }

  measure: avg_days_to_unenrollment_confirmed {
    type: average
    label: "Avg days to unenrollment is completed."
    value_format: "0.00"
    sql: ${hours_to_unenrollment_confirmed} / 24 ;;
    drill_fields: [detail*]
  }
}
