view: fact_eor_employee_onboarding_logs {
  sql_table_name: "DBT_EOR"."FACT_EOR_EMPLOYEE_ONBOARDING_LOGS"
    ;;

  dimension: actioner_email {
    type: string
    sql: ${TABLE}."ACTIONER_EMAIL" ;;
  }

  dimension: actioner_user_id {
    type: number
    sql: ${TABLE}."ACTIONER_USER_ID" ;;
  }

  dimension: duration_in_hours {
    type: number
    sql: ${TABLE}."DURATION_IN_HOURS" ;;
  }

  dimension: duration_in_minutes {
    type: number
    sql: ${TABLE}."DURATION_IN_MINUTES" ;;
  }

  dimension: event_name {
    type: string
    sql: ${TABLE}."EVENT_NAME" ;;
  }


  dimension: is_most_recent_event_type  {
    type: yesno
    sql: ${TABLE}."IS_MOST_RECENT_EVENT_TYPE" ;;
    description: "Flag indicating if each event type is most recent one per onboarding."
  }

  dimension: next_id {
    type: number
    sql: ${TABLE}."NEXT_ID" ;;
  }

  dimension: next_status {
    type: string
    sql: ${TABLE}."NEXT_STATUS" ;;
  }

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  dimension_group: next_status_timestamp {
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
    sql: CAST(${TABLE}."NEXT_STATUS_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension: onboarding_flow_id {
    type: number
    sql: ${TABLE}."ONBOARDING_FLOW_ID" ;;
  }

  dimension: previous_id {
    type: number
    sql: ${TABLE}."PREVIOUS_ID" ;;
  }

  dimension: previous_status {
    type: string
    sql: ${TABLE}."PREVIOUS_STATUS" ;;
  }

  dimension_group: previous_status_timestamp {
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
    sql: CAST(${TABLE}."PREVIOUS_STATUS_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension: is_actioner_deel_agent {
    type: yesno
    sql: case when ${TABLE}."ACTIONER_EMAIL" ilike any('%@deel.%', '%@letsdeel.%') then true else false end;;
  }

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: count_ea_sent {
    type: count
    label: "Count actions - EA sent"
    filters: [event_name: "EX Sends EA"]
    drill_fields: [detail*]
    description: "Count following events:
      EX Sends EA"
  }

  measure: count_additional_details_checks {
    type: count
    label: "Count actions - Additional info checks"
    filters: [event_name: "EX reviewed and approved additional details,
      EX reviewed and rejected additional details"]
    drill_fields: [detail*]
    description: "Count following events:
      EX reviewed and approved additional details,
      EX reviewed and rejected additional details"
  }

  measure: count_work_eligibility_checks {
    type: count
    label: "Count actions - Work Eligibility checks"
    filters: [event_name: "EX reviewed and approved Work Eligibility,
      EX reviewed and rejected Work Eligibility,
      EX reviewed and approved Work Eligibility after on-hold"]
    drill_fields: [detail*]
    description: "Count following events:
      EX reviewed and approved Work Eligibility,
      EX reviewed and rejected Work Eligibility,
      EX reviewed and approved Work Eligibility after on-hold"
  }

  measure: count_compliance_docs_checks {
    type: count
    label: "Count actions - Compliance Docs checks"
    filters: [event_name: "EX reviewed and approved Compliance Docs,
      EX reviewed and rejected Compliance Docs,
      EX reviewed Compliance Docs and needs additional employee submit"]
    drill_fields: [detail*]
    description: "Count following events:
      EX reviewed and approved Compliance Docs,
      EX reviewed and rejected Compliance Docs,
      EX reviewed Compliance Docs and needs additional employee submit"
  }

  measure: count_payroll_checks {
    type: count
    label: "Count actions - Payroll checks"
    filters: [event_name: "EX reviewed and approved Payroll and compliance details"]
    drill_fields: [detail*]
    description: "Count following events:
      EX reviewed and approved Payroll and compliance details"
  }

# Processing times

  #General processing time (all EX actions)

  measure: avg_duration_ex_checks_hours {
    type: average
    group_label: "Processing times"
    label: "AVG duration - EX checks [hours]"
    sql: ${duration_in_hours} ;;
    value_format_name: duration_hours
    filters: [event_name: "EX reviewed and approved Work Eligibility,
      EX reviewed and rejected Work Eligibility,
      EX reviewed and approved Work Eligibility after on-hold,
      EX reviewed and approved Compliance Docs,
      EX reviewed and rejected Compliance Docs,
      EX reviewed Compliance Docs and needs additional employee submit,
      EX reviewed and approved Payroll and compliance details,
      EX reviewed and approved additional details,
      EX reviewed and rejected additional details,
      EX Sends EA"]
    drill_fields: [detail*]
    description: "Average processing time in hours based on following events:
      EX reviewed and approved Work Eligibility,
      EX reviewed and rejected Work Eligibility,
      EX reviewed and approved Work Eligibility after on-hold,
      EX reviewed and approved Compliance Docs,
      EX reviewed and rejected Compliance Docs,
      EX reviewed Compliance Docs and needs additional employee submit,
      EX reviewed and approved Payroll and compliance details,
      EX reviewed and approved additional details,
      EX reviewed and rejected additional details,
      EX Sends EA"
  }

  measure: median_duration_ex_checks_hours {
    type: number
    group_label: "Processing times"
    label: "MEDIAN duration - EX checks [hours]"
    sql: median(case when ${event_name} in ('EX reviewed and approved Work Eligibility',
      'EX reviewed and rejected Work Eligibility',
      'EX reviewed and approved Work Eligibility after on-hold',
      'EX reviewed and approved Compliance Docs',
      'EX reviewed and rejected Compliance Docs',
      'EX reviewed Compliance Docs and needs additional employee submit',
      'EX reviewed and approved Payroll and compliance details',
      'EX reviewed and approved additional details',
      'EX reviewed and rejected additional details',
      'EX Sends EA') then ${duration_in_hours} end) ;;
    value_format_name: duration_hours
    drill_fields: [detail*]
    description: "Average processing time in hours based on following events:
      EX reviewed and approved Work Eligibility,
      EX reviewed and rejected Work Eligibility,
      EX reviewed and approved Work Eligibility after on-hold,
      EX reviewed and approved Compliance Docs,
      EX reviewed and rejected Compliance Docs,
      EX reviewed Compliance Docs and needs additional employee submit,
      EX reviewed and approved Payroll and compliance details,
      EX reviewed and approved additional details,
      EX reviewed and rejected additional details,
      EX Sends EA"
  }


  # EX sent EA - processing time
  measure: avg_duration_ea_sent_hours {
    type: average
    group_label: "Processing times"
    label: "AVG duration - EA sent [hours]"
    sql: ${duration_in_hours} ;;
    value_format_name: duration_hours
    filters: [event_name: "EX Sends EA"]
    drill_fields: [detail*]
    description: "Average processing time in hours based on following events:
      EX Sends EA"
  }

  measure: median_duration_ea_sent_hours {
    type: number
    group_label: "Processing times"
    label: "MEDIAN duration - EA sent [hours]"
    sql: median(case when ${event_name} in ('EX Sends EA') then ${duration_in_hours} end) ;;
    value_format_name: duration_hours
    drill_fields: [detail*]
    description: "Average processing time in hours based on following events:
      EX Sends EA"
  }

  # Additional details check - processing time
  measure: avg_duration_additional_details_check_hours {
    type: average
    group_label: "Processing times"
    label: "AVG duration - Additional Details check [hours]"
    sql: ${duration_in_hours} ;;
    value_format_name: duration_hours
    filters: [event_name: "EX reviewed and approved additional details,
      EX reviewed and rejected additional details"]
    drill_fields: [detail*]
    description: "Average processing time in hours based on following events:
      EX reviewed and approved additional details,
      EX reviewed and rejected additional details"
  }

  measure: median_duration_additional_details_check_hours {
    type: number
    group_label: "Processing times"
    label: "MEDIAN duration - Additional Details check [hours]"
    sql: median(case when ${event_name} in ('EX reviewed and approved additional details', 'EX reviewed and rejected additional details') then ${duration_in_hours} end) ;;
    value_format_name: duration_hours
    drill_fields: [detail*]
    description: "Average processing time in hours based on following events:
      EX reviewed and approved additional details,
      EX reviewed and rejected additional details"
  }

  # Work eligibility check - processing time
  measure: avg_duration_work_eligibility_check_hours {
    type: average
    group_label: "Processing times"
    label: "AVG duration - Work Eligibility check [hours]"
    sql: ${duration_in_hours} ;;
    value_format_name: duration_hours
    filters: [event_name: "EX reviewed and approved Work Eligibility,
      EX reviewed and rejected Work Eligibility,
      EX reviewed and approved Work Eligibility after on-hold"]
    drill_fields: [detail*]
    description: "Average processing time in hours based on following events:
      EX reviewed and approved Work Eligibility,
      EX reviewed and rejected Work Eligibility,
      EX reviewed and approved Work Eligibility after on-hold"
  }

  measure: median_duration_work_eligibility_check_hours {
    type: number
    group_label: "Processing times"
    label: "MEDIAN duration - Work Eligibility check [hours]"
    sql: median(case when ${event_name} in ('EX reviewed and approved Work Eligibility',
      'EX reviewed and rejected Work Eligibility',
      'EX reviewed and approved Work Eligibility after on-hold') then ${duration_in_hours} end) ;;
    value_format_name: duration_hours
    drill_fields: [detail*]
    description: "Average processing time in hours based on following events:
      EX reviewed and approved Work Eligibility,
      EX reviewed and rejected Work Eligibility,
      EX reviewed and approved Work Eligibility after on-hold"
  }

  # Compliance docs check - processing time
  measure: avg_duration_compliance_docs_check_hours {
    type: average
    group_label: "Processing times"
    label: "AVG duration - Compliance Docs check [hours]"
    sql: ${duration_in_hours} ;;
    value_format_name: duration_hours
    filters: [event_name: "EX reviewed and approved Compliance Docs,
      EX reviewed and rejected Compliance Docs,
      EX reviewed Compliance Docs and needs additional employee submit"]
    drill_fields: [detail*]
    description: "Average processing time in hours based on following events:
      EX reviewed and approved Compliance Docs,
      EX reviewed and rejected Compliance Docs,
      EX reviewed Compliance Docs and needs additional employee submit"
  }

  measure: median_duration_compliance_docs_check_hours {
    type: number
    group_label: "Processing times"
    label: "MEDIAN duration - Compliance Docs check [hours]"
    sql: median(case when ${event_name} in ('EX reviewed and approved Compliance Docs',
      'EX reviewed and rejected Compliance Docs',
      'EX reviewed Compliance Docs and needs additional employee submit') then ${duration_in_hours} end) ;;
    value_format_name: duration_hours
    drill_fields: [detail*]
    description: "Average processing time in hours based on following events:
      EX reviewed and approved Compliance Docs,
      EX reviewed and rejected Compliance Docs,
      EX reviewed Compliance Docs and needs additional employee submit"
  }

  # Payroll check - processing time
  measure: avg_duration_payroll_check_hours {
    type: average
    group_label: "Processing times"
    label: "AVG duration - Payroll check [hours]"
    sql: ${duration_in_hours} ;;
    value_format_name: duration_hours
    filters: [event_name: "EX reviewed and approved Payroll and compliance details"]
    drill_fields: [detail*]
    description: "Average processing time in hours based on following events:
      EX reviewed and approved Payroll and compliance details"
  }

  measure: median_duration_payroll_check_hours {
    type: number
    group_label: "Processing times"
    label: "MEDIAN duration - Payroll check [hours]"
    sql: median(case when ${event_name} in ('EX reviewed and approved Payroll and compliance details') then ${duration_in_hours} end) ;;
    value_format_name: duration_hours
    drill_fields: [detail*]
    description: "Average processing time in hours based on following events:
      EX reviewed and approved Payroll and compliance details"
  }

################
#     SETS     #
################

  set: detail {
    fields: [
      onboarding_flow_id,
      event_name,
      previous_status,
      previous_status_timestamp_time,
      next_status,
      next_status_timestamp_time,
      duration_in_hours,
      duration_in_minutes,
      actioner_email,
      is_actioner_deel_agent
    ]
  }
}
