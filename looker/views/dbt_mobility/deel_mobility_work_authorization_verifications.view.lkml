view: deel_mobility_work_authorization_verifications {
    sql_table_name:
        -- if dev -- dev_analytics.dbt_mobility.deel_mobility_work_authorization_verifications
        -- if prod -- analytics.dbt_mobility.deel_mobility_work_authorization_verifications
    ;;

  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: string
    sql: ${TABLE}."ID" ;;
    link: {
      label: "Internal Website Link"
      url: "https://admin.deel.network/mobility/work-authorization-verifications/{{ value }}"
    }
    label: "WAV ID"
  }

  dimension: agent_profile_id {
    type: string
    sql: ${TABLE}."AGENT_PROFILE_ID" ;;
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension: customer_success_profile_id {
    type: string
    sql: ${TABLE}."CUSTOMER_SUCCESS_PROFILE_ID" ;;
  }

  dimension: employee_experience_profile_id {
    type: string
    sql: ${TABLE}."EMPLOYEE_EXPERIENCE_PROFILE_ID" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: applicant_id {
    type: string
    sql: ${TABLE}."APPLICANT_ID" ;;
  }

  dimension: applicant_profile_id {
    type: number
    sql: ${TABLE}."APPLICANT_PROFILE_ID" ;;
  }

  dimension: dynamic_timeframe_wav_decision {
    type: string
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' then to_char(${wav_decision_date})
        when {% parameter timeframe_picker %} = 'Week' then to_char(${wav_decision_week})
        when {% parameter timeframe_picker %} = 'Month' then to_char(${wav_decision_month})
        when {% parameter timeframe_picker %} = 'Quarter' then to_char(${wav_decision_quarter})
      end ;;
      description: "Label to choose the time frame for the wav decision date"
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
    description: "Label to choose the time frame for the wav created date"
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

  dimension_group:  wav_decision {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."WAV_DECISION_DATE" ;;
    description: "The date the WAV was closed with a decision"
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

  dimension_group: approved_first_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."APPROVED_FIRST_TIMESTAMP" ;;
  }

  dimension_group: backlog_first_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."BACKLOG_FIRST_TIMESTAMP" ;;
  }

  dimension_group: backlog_last_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."BACKLOG_LAST_TIMESTAMP" ;;
  }

  dimension_group: cancelled_first_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CANCELLED_FIRST_TIMESTAMP" ;;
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

  dimension_group: rejected_first_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."REJECTED_FIRST_TIMESTAMP" ;;
  }

  dimension_group: rejected_last_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."REJECTED_LAST_TIMESTAMP" ;;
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

  dimension_group: waiting_employee_document_first_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."WAITING_EMPLOYEE_DOCUMENT_FIRST_TIMESTAMP" ;;
  }

  dimension_group: waiting_employee_document_last_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."WAITING_EMPLOYEE_DOCUMENT_LAST_TIMESTAMP" ;;
  }

  dimension_group: waiting_employee_info_first_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."WAITING_EMPLOYEE_INFO_FIRST_TIMESTAMP" ;;
  }

  dimension_group: waiting_employee_info_last_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."WAITING_EMPLOYEE_INFO_LAST_TIMESTAMP" ;;
  }

  dimension_group: waiting_partner_first_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."WAITING_PARTNER_FIRST_TIMESTAMP" ;;
  }

  dimension_group: waiting_partner_last_timestamp {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."WAITING_PARTNER_LAST_TIMESTAMP" ;;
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

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: is_complete {
    type: yesno
    sql: coalesce(${status} IN ('APPROVED', 'REJECTED', 'CANCELLED'), FALSE) ;;
    description: "Whether the WAV is in approved, rejected or cancelled status"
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

  dimension: hours_in_waiting_legal {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_WAITING_LEGAL" ;;
  }

  dimension: hours_in_waiting_employee_info {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_WAITING_EMPLOYEE_INFO" ;;
  }

  dimension: hours_in_waiting_employee_document {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_WAITING_EMPLOYEE_DOCUMENT" ;;
  }

  dimension: hours_in_waiting_partner{
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_WAITING_PARTNER" ;;
  }

  dimension: hours_in_in_progress {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_IN_PROGRESS" ;;
  }

  dimension: hours_in_rejected {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_REJECTED" ;;
  }

  dimension: hours_in_approved {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_APPROVED" ;;
  }

  dimension: hours_in_reopened {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_REOPENED" ;;
  }

  dimension: hours_in_waiting_submission {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_WAITING_SUBMISSION" ;;
  }

  dimension: hours_to_process_via {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."TOTAL_HOURS_TO_PROCESS_VIA" ;;
  }

  dimension: hours_to_process_wav {
    type: number
    sql: ${TABLE}."TOTAL_HOURS_TO_PROCESS_WAV" ;;
  }

  dimension: hours_to_process_wav_actionable_by_deel {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_TO_PROCESS_WAV_ACTIONABLE_BY_DEEL" ;;
  }

  dimension: hours_to_first_response {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}."HOURS_TO_FIRST_RESPONSE" ;;
  }

############### PARAMETERS ################

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

############### MEASURES ################


  measure: count {
    type: count
    drill_fields: [wav_drill_set*]
  }

  measure: count_approved {
    type: count
    filters: [status: "APPROVED"]
    drill_fields: [wav_drill_set*]
  }

  measure: count_rejected {
    type: count
    filters: [status: "REJECTED"]
    drill_fields: [wav_drill_set*]
  }

  measure: count_complete {
    type: count
    filters: [status: "APPROVED, REJECTED, CANCELLED"]
    drill_fields: [wav_drill_set*]
  }

  measure: avg_hours_in_waiting_assignment {
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_waiting_assignment} ;;
    drill_fields: [wav_drill_set*]
  }

  measure: avg_hours_in_backlog {
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_backlog} ;;
    drill_fields: [wav_drill_set*]
  }

  measure: avg_hours_in_waiting_legal {
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_waiting_legal} ;;
    drill_fields: [wav_drill_set*]
  }

  measure: avg_hours_in_waiting_employee_info {
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_waiting_employee_info} ;;
    drill_fields: [wav_drill_set*]
  }

  measure: avg_hours_in_waiting_employee_document {
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_waiting_employee_document} ;;
    drill_fields: [wav_drill_set*]
  }

  measure: avg_hours_in_waiting_partner{
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_waiting_partner} ;;
    drill_fields: [wav_drill_set*]
  }

  measure: avg_hours_in_inprogress {
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_in_progress} ;;
    drill_fields: [wav_drill_set*]
  }

  measure: avg_hours_in_rejected {
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_rejected} ;;
    drill_fields: [wav_drill_set*]
  }

  measure: avg_hours_in_reopened {
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_reopened} ;;
    drill_fields: [wav_drill_set*]
  }

  measure: avg_hours_in_waiting_submission {
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_waiting_submission} ;;
    drill_fields: [wav_drill_set*]
  }

  measure: avg_hours_to_process_wav {
    type: average
    value_format_name: decimal_2
    sql: ${hours_to_process_wav} ;;
    drill_fields: [wav_drill_set*]
  }

  measure: avg_wav_tickets_complete {
    type: average
    value_format_name: decimal_2
    sql: sum(case when ${is_complete} = TRUE then 1 else 0 end)  ;;
    drill_fields: [wav_drill_set*]
  }

  measure: avg_hours_to_process_wav_actionable_by_deel {
    type: average
    value_format_name: decimal_2
    sql: ${hours_to_process_wav_actionable_by_deel}  ;;
    drill_fields: [wav_drill_set*]
  }

  ############### SETS ################
  set: wav_drill_set {
    fields: [id, company_name, applicant_full_name, applicant_nationality, applicant_profile_id, wav_decision_date, hours_to_process_wav]
  }

}
