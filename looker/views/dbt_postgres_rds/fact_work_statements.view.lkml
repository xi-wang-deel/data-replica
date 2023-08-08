view: fact_work_statements {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_WORK_STATEMENTS"
    ;;

  dimension: work_statement_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."WORK_STATEMENT_ID" ;;
  }

  dimension: amended_fields {
    type: string
    sql: ${TABLE}."AMENDED_FIELDS" ;;
  }

  dimension: number_of_fields_amended {
    type: number
    sql: array_size(${TABLE}."AMENDED_FIELDS") ;;
  }

  dimension: attachment {
    type: string
    sql: ${TABLE}."ATTACHMENT" ;;
  }

  dimension: client_id {
    type: number
    sql: ${TABLE}."CLIENT_ID" ;;
  }

  dimension: client_signature {
    type: string
    sql: ${TABLE}."CLIENT_SIGNATURE" ;;
  }

  dimension_group: client_signed_at {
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
    sql: CAST(${TABLE}."CLIENT_SIGNED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: completion {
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
    sql: CAST(${TABLE}."COMPLETION_DATE" AS TIMESTAMP_NTZ);;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension_group: contractor_signed_at {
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
    sql: CAST(${TABLE}."CONTRACTOR_SIGNED_AT" AS TIMESTAMP_NTZ)  ;;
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

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: custom_name {
    type: string
    sql: ${TABLE}."CUSTOM_NAME" ;;
  }

  dimension: custom_payment_due_days {
    type: number
    sql: ${TABLE}."CUSTOM_PAYMENT_DUE_DAYS" ;;
  }

  dimension: cycle_end {
    type: number
    sql: ${TABLE}."CYCLE_END" ;;
  }

  dimension: cycle_end_type {
    type: string
    sql: ${TABLE}."CYCLE_END_TYPE" ;;
  }

  dimension: cycle_scale {
    type: string
    sql: ${TABLE}."CYCLE_SCALE" ;;
  }


  dimension: delegatee_id {
    type: number
    sql: ${TABLE}."DELEGATEE_ID" ;;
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

  dimension_group: effective {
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
    sql: CAST(${TABLE}."EFFECTIVE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: next_or_current_effective {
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
    sql: CAST(${TABLE}."NEXT_OR_CURRENT_EFFECTIVE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: first_cycle_day {
    type: number
    sql: ${TABLE}."FIRST_CYCLE_DAY" ;;
  }

  dimension_group: first_pay {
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
    sql: CAST(${TABLE}."FIRST_PAY_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: first_payment {
    type: number
    sql: ${TABLE}."FIRST_PAYMENT" ;;
  }

  dimension: is_only_client_reports {
    type: yesno
    sql: ${TABLE}."IS_ONLY_CLIENT_REPORTS" ;;
  }

  dimension: is_pay_before_weekends {
    type: yesno
    sql: ${TABLE}."IS_PAY_BEFORE_WEEKENDS" ;;
  }

  dimension: job_title_id {
    type: number
    sql: ${TABLE}."JOB_TITLE_ID" ;;
  }

  dimension: job_title_name {
    type: string
    sql: ${TABLE}."JOB_TITLE_NAME" ;;
  }

  dimension: payment_due_days {
    type: number
    sql: ${TABLE}."PAYMENT_DUE_DAYS" ;;
  }

  dimension: payment_due_type {
    type: string
    sql: ${TABLE}."PAYMENT_DUE_TYPE" ;;
  }

  dimension: rate {
    type: number
    sql: ${TABLE}."RATE" ;;
  }

  dimension: scale {
    type: string
    sql: ${TABLE}."SCALE" ;;
  }

  dimension: scope {
    type: string
    sql: ${TABLE}."SCOPE" ;;
  }

  dimension: second_cycle_day {
    type: number
    sql: ${TABLE}."SECOND_CYCLE_DAY" ;;
  }

  dimension: seniority_id {
    type: number
    sql: ${TABLE}."SENIORITY_ID" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: termination_notice_days {
    type: number
    sql: ${TABLE}."TERMINATION_NOTICE_DAYS" ;;
  }

  dimension_group: updated_at {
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

  dimension_group: invite_sent_at {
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
    sql: CAST(${TABLE}."INVITE_SENT_AT" AS TIMESTAMP_NTZ) ;;
  }

  #####################
  # CUSTOM DIMENSIONS
  #####################

  dimension: time_for_client_to_sign_amendment {
    type: number
    sql: datediff(minute, ${created_date}, ${client_signed_at_date}) / 60;;
  }

  dimension: time_for_contractor_to_sign_amendment {
    type: number
    sql: datediff(minute, ${client_signed_at_date}, ${contractor_signed_at_date}) / 60;;
  }

  # to calculate client signing time when (i) the client creates the contract and (ii) the client signing is not the same person as the person creating the contract
  dimension: time_invite_at_sent_to_client_signed_at {
    label: "# Hours Invite Sent At To Client Signed"
    description: "Number of hours between the moment client A sends the invite to client B to sign on their behalf and the moment client B signs"
    type: number
    value_format: "0.00"
    sql: datediff('hour', ${invite_sent_at_raw}, ${client_signed_at_raw}) ;;
  }

  ###############
  # MEASURES
  ###############

  measure: count {
    type: count
    drill_fields: [work_statement_id]
  }

  measure: count_distinct_ws {
    type: count_distinct
    sql: ${work_statement_id} ;;
    drill_fields: [work_statement_id]
  }

  measure: avg_time_amendment_signed_by_client {
    type: average
    label: "Avg. Time for client to sign amendment."
    sql: ${time_for_client_to_sign_amendment} ;;
  }

  measure: median_time_amendment_signed_by_client {
    type: median
    label: "P50 Time for client to sign amendment."
    sql: ${time_for_client_to_sign_amendment} ;;
  }

  measure: avg_time_amendment_signed_by_contractor {
    type: average
    value_format: "0.00"
    label: "Avg. Time for contractor to sign amendment."
    sql: ${time_for_contractor_to_sign_amendment} ;;
  }

  measure: median_time_amendment_signed_by_contractor {
    type: median
    label: "P50 Time for contractor to sign amendment."
    sql: ${time_for_contractor_to_sign_amendment} ;;
  }

  measure: average_time_invite_at_sent_to_client_signed {
    type: average
    label: "Avg # Hours Invite Sent At To Client Signed"
    description: "Average number of hours between the moment client A sends the invite to client B to sign on their behalf and the moment client B signs"
    value_format: "0.00"
    sql: ${time_invite_at_sent_to_client_signed_at} ;;
    drill_fields: [fact_contracts.detail*]
  }

  measure: median_time_invite_at_sent_to_client_signed {
    type: median
    label: "Median # Hours Invite Sent At To Client Signed"
    description: "Median number of hours between the moment client A sends the invite to client B to sign on their behalf and the moment client B signs"
    value_format: "0.00"
    sql: ${time_invite_at_sent_to_client_signed_at} ;;
    drill_fields: [fact_contracts.detail*]
  }
}
