view: deel_mobility_visa_immigration_assessments {
    sql_table_name:
        -- if dev -- dev_analytics.dbt_mobility.deel_mobility_visa_immigration_assessments
        -- if prod -- analytics.dbt_mobility.deel_mobility_visa_immigration_assessments
    ;;

  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: string
    sql: ${TABLE}."ID" ;;
    link: {
      label: "Internal Website Link"
      url: "https://admin.deel.network/mobility/visa-immigration-assessments/{{ value }}"
    }
    label: "VIA ID"
  }

  dimension: agent_profile_id {
    type: string
    sql: ${TABLE}."AGENT_PROFILE_ID" ;;
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension: applicant_id {
    type: string
    sql: ${TABLE}."APPLICANT_ID" ;;
  }

  dimension: applicant_profile_id {
    type: number
    sql: ${TABLE}."APPLICANT_PROFILE_ID" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: customer_success_profile_id {
    type: number
    sql: ${TABLE}."CUSTOMER_SUCCESS_PROFILE_ID" ;;
  }

  dimension: employee_experience_profile_id {
    type: number
    sql: ${TABLE}."EMPLOYEE_EXPERIENCE_PROFILE_ID" ;;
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
    sql: ${TABLE}."CREATED_AT" ;;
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
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  dimension_group: via_decision {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."VIA_DECISION_DATE" ;;
  }

  dimension_group: cancelled_first_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CANCELLED_FIRST_TIMESTAMP" ;;
  }

  dimension_group: completed_first_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."COMPLETED_FIRST_TIMESTAMP" ;;
  }

  dimension_group: fee_rejected_first_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."FEE_REJECTED_FIRST_TIMESTAMP" ;;
  }

  dimension_group: fee_rejected_last_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."FEE_REJECTED_LAST_TIMESTAMP" ;;
  }

  dimension_group: in_progress_first_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."IN_PROGRESS_FIRST_TIMESTAMP" ;;
  }

  dimension_group: in_progress_last_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."IN_PROGRESS_LAST_TIMESTAMP" ;;
  }

  dimension_group: ineligible_first_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."INELIGIBLE_FIRST_TIMESTAMP" ;;
  }

  dimension_group: ineligible_last_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."INELIGIBLE_LAST_TIMESTAMP" ;;
  }

  dimension_group: waiting_assignment_first_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."WAITING_ASSIGNMENT_FIRST_TIMESTAMP" ;;
  }

  dimension_group: waiting_assignment_last_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."WAITING_ASSIGNMENT_LAST_TIMESTAMP" ;;
  }

  dimension_group: waiting_fee_approval_first_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."WAITING_FEE_APPROVAL_FIRST_TIMESTAMP" ;;
  }

  dimension_group: waiting_fee_approval_last_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."WAITING_FEE_APPROVAL_LAST_TIMESTAMP" ;;
  }

  dimension_group: waiting_fee_payment_first_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."WAITING_FEE_PAYMENT_FIRST_TIMESTAMP" ;;
  }

  dimension_group: waiting_fee_payment_last_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."WAITING_FEE_PAYMENT_LAST_TIMESTAMP" ;;
  }

  dimension_group: waiting_information_first_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."WAITING_INFORMATION_FIRST_TIMESTAMP" ;;
  }

  dimension_group: waiting_information_last_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."WAITING_INFORMATION_LAST_TIMESTAMP" ;;
  }

  dimension: dynamic_timeframe_created {
    type: string
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' then to_char(${created_date})
        when {% parameter timeframe_picker %} = 'Week' then to_char(${created_week})
        when {% parameter timeframe_picker %} = 'Month' then to_char(${created_month})
        when {% parameter timeframe_picker %} = 'Quarter' then to_char(${created_quarter})
      end ;;
    description: "Dimension to change the timeframe for the VIA created date"
  }

  dimension: dynamic_timeframe_via_decision {
    type: string
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' then to_char(${via_decision_date})
        when {% parameter timeframe_picker %} = 'Week' then to_char(${via_decision_week})
        when {% parameter timeframe_picker %} = 'Month' then to_char(${via_decision_month})
        when {% parameter timeframe_picker %} = 'Quarter' then to_char(${via_decision_quarter})
      end ;;
    description: "Dimension to change the timeframe for the VIA decision date"
  }

  dimension: applicant_full_name {
    type: string
    sql: ${TABLE}."APPLICANT_FULL_NAME" ;;
  }

  dimension: applicant_nationality {
    type: string
    sql: ${TABLE}."APPLICANT_NATIONALITY" ;;
  }

  dimension: applicant_profile_type {
    type: string
    sql: ${TABLE}."APPLICANT_PROFILE_TYPE" ;;
  }

  dimension: applicant_residence_country {
    type: string
    sql: ${TABLE}."APPLICANT_RESIDENCE_COUNTRY" ;;
  }

  dimension: company_name {
    type: string
    sql: ${TABLE}."COMPANY_NAME" ;;
  }

  dimension: note {
    type: string
    sql: ${TABLE}."NOTE" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."VIA_TYPE" ;;
  }

  dimension: hours_in_waiting_assignment {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_WAITING_ASSIGNMENT" ;;
  }

  dimension: hours_in_backlog {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_BACKLOG" ;;
  }

  dimension: hours_in_waiting_fee_payment {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_WAITING_FEE_PAYMENT" ;;
  }

  dimension: hours_in_waiting_fee_approval {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_WAITING_FEE_APPROVAL" ;;
  }

  dimension: hours_in_waiting_information {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_WAITING_INFORMATION" ;;
  }

  dimension: hours_in_employee_update {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_EMPLOYEE_UPDATE" ;;
  }

  dimension: hours_in_in_progress {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_IN_PROGRESS" ;;
  }

  dimension: hours_in_ineligible {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_INELIGIBLE" ;;
  }

  dimension: hours_in_done {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_DONE" ;;
  }

  dimension: hours_in_reopened {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_REOPENED" ;;
  }

  dimension: hours_to_process_via {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."TOTAL_HOURS_TO_PROCESS_VIA" ;;
  }

  dimension: hours_to_process_via_actionable_by_deel {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_TO_PROCESS_VIA_ACTIONABLE_BY_DEEL" ;;
  }

  dimension: hours_to_first_response {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_TO_FIRST_RESPONSE" ;;
  }

############### PARAMETER #########################

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

############### MEASURES #########################

  measure: count {
    type: count
    drill_fields: [via_drill*]
  }

  measure: count_completed {
    type: count
    filters: [status: "INELIGIBLE, DONE, CANCELLED"]
    drill_fields: [via_drill*]
    description: "Number of VIA marked as ineligible, done or cancelled"
  }

  measure: avg_hours_in_waiting_assignment {
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_waiting_assignment} ;;
    drill_fields: [via_drill*]
  }

  measure: avg_hours_in_backlog {
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_backlog} ;;
    drill_fields: [via_drill*]
  }

  measure: avg_hours_in_waiting_fee_payment {
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_waiting_fee_payment} ;;
    drill_fields: [via_drill*]
  }

  measure: avg_hours_in_waiting_fee_approval {
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_waiting_fee_approval} ;;
    drill_fields: [via_drill*]
  }

  measure: avg_hours_in_waiting_information {
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_waiting_information} ;;
    drill_fields: [via_drill*]
  }

  measure: avg_hours_in_employee_update {
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_employee_update} ;;
    drill_fields: [via_drill*]
  }

  measure: avg_hours_in_inprogress {
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_in_progress} ;;
    drill_fields: [via_drill*]
  }

  measure: avg_hours_in_ineligible {
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_ineligible} ;;
    drill_fields: [via_drill*]
  }

  measure: avg_hours_in_reopened {
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_reopened} ;;
    drill_fields: [via_drill*]
  }

  measure: avg_hours_to_process_via {
    type: average
    value_format_name: decimal_2
    sql: ${hours_to_process_via} ;;
    drill_fields: [via_drill*]
    description: "Avg Hours to process VIA which takes into account the sum of all other status"
  }

############### SETS #########################

  set: via_drill {
    fields: [id, company_name, applicant_full_name, status, hours_to_process_via, via_decision_date ]
  }

}
