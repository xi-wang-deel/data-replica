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

  measure: count_additional_info_approved {
    type: count
    label: "Count actions - Additional info approved"
    filters: [event_name: "EX reviewed and approved additional details"]
    drill_fields: [detail*]
    description: "Count following events:
                  EX reviewed and approved additional details"
  }

  measure: count_ex_checks {
    type: count
    label: "Count actions - EX compliance checks"
    filters: [event_name: "EX reviewed and approved Work Eligibility,
            EX reviewed and approved Compliance Docs,
            EX reviewed and approved Payroll and compliance details,
            EX reviewed and rejected Compliance Docs,
            EX reviewed and rejected Work Eligibility,
            EX reviewed and approved Work Eligibility after on-hold,
            EX reviewed and rejected additional details,
            EX reviewed Compliance Docs and needs additional employee submit"]
    drill_fields: [detail*]
    description: "Count following events:
            EX reviewed and approved Work Eligibility,
            EX reviewed and approved Compliance Docs,
            EX reviewed and approved Payroll and compliance details,
            EX reviewed and rejected Compliance Docs,
            EX reviewed and rejected Work Eligibility,
            EX reviewed and approved Work Eligibility after on-hold,
            EX reviewed and rejected additional details,
            EX reviewed Compliance Docs and needs additional employee submit"
  }

  measure: avg_processing_time_ex_checks_hours {
    type: average
    label: "AVG EX turnaround time [hours]"
    sql: ${duration_in_hours} ;;
    filters: [event_name: "EX reviewed and approved Work Eligibility,
            EX reviewed and approved Compliance Docs,
            EX reviewed and approved Payroll and compliance details,
            EX reviewed and rejected Compliance Docs,
            EX reviewed and rejected Work Eligibility,
            EX reviewed and approved Work Eligibility after on-hold,
            EX reviewed and rejected additional details,
            EX reviewed Compliance Docs and needs additional employee submit,
            EX reviewed and approved additional details,
            EX Sends EA"]
    drill_fields: [detail*]
    description: "Average processing time in hours based on following events:
            EX reviewed and approved Work Eligibility,
            EX reviewed and approved Compliance Docs,
            EX reviewed and approved Payroll and compliance details,
            EX reviewed and rejected Compliance Docs,
            EX reviewed and rejected Work Eligibility,
            EX reviewed and approved Work Eligibility after on-hold,
            EX reviewed and rejected additional details,
            EX reviewed Compliance Docs and needs additional employee submit,
            EX reviewed and approved additional details,
            EX Sends EA"
  }

  measure: median_processing_time_ex_checks_hours {
    type: number
    label: "MEDIAN EX turnaround time [hours]"
    sql: median(case when ${event_name} in ('EX reviewed and approved Work Eligibility',
            'EX reviewed and approved Compliance Docs',
            'EX reviewed and approved Payroll and compliance details',
            'EX reviewed and rejected Compliance Docs',
            'EX reviewed and rejected Work Eligibility',
            'EX reviewed and approved Work Eligibility after on-hold',
            'EX reviewed and rejected additional details',
            'EX reviewed Compliance Docs and needs additional employee submit',
            'EX reviewed and approved additional details',
            'EX Sends EA') then ${duration_in_hours} end) ;;
    drill_fields: [detail*]
    description: "Average processing time in hours based on following events:
              EX reviewed and approved Work Eligibility,
              EX reviewed and approved Compliance Docs,
              EX reviewed and approved Payroll and compliance details,
              EX reviewed and rejected Compliance Docs,
              EX reviewed and rejected Work Eligibility,
              EX reviewed and approved Work Eligibility after on-hold,
              EX reviewed and rejected additional details,
              EX reviewed Compliance Docs and needs additional employee submit,
              EX reviewed and approved additional details,
              EX Sends EA"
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
