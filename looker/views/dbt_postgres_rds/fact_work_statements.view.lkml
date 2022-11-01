view: fact_work_statements {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_WORK_STATEMENTS"
    ;;

  dimension: amended_fields {
    type: string
    sql: ${TABLE}."AMENDED_FIELDS" ;;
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
    sql: ${TABLE}.CAST(${TABLE}."COMPLETION_DATE" AS TIMESTAMP_NTZ) ;;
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
    sql: ${TABLE}.CAST(${TABLE}."DELETED_AT" AS TIMESTAMP_NTZ) ;;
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
    sql: ${TABLE}.CAST(${TABLE}."EFFECTIVE_DATE" AS TIMESTAMP_NTZ) ;;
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
    sql: ${TABLE}.CAST(${TABLE}."FIRST_PAY_DATE" AS TIMESTAMP_NTZ) ;;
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
    sql: ${TABLE}.CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: work_statement_id {
    type: number
    sql: ${TABLE}."WORK_STATEMENT_ID" ;;
  }

  dimension: time_for_client_to_sign_amendment {
    type: number
    sql: case when datediff(millisecond, ${created_date}, ${client_signed_at_date}) > 0 then
                   datediff(minute, ${created_date}, ${client_signed_at_date}) / 60
              end;;
  }

  dimension: time_for_contractor_to_sign_amendment {
    type: number
    sql: case when datediff(millisecond, ${client_signed_at_date}, ${contractor_signed_at_date}) > 0 then
                   datediff(minute, ${client_signed_at_date}, ${contractor_signed_at_date}) / 60
              end;;
  }

  measure: count {
    type: count
    drill_fields: [custom_name, job_title_name]
  }

  measure: count_distinct_ws {
    type: count_distinct
    sql: ${work_statement_id} ;;
    drill_fields: [work_statement_id]
  }

  measure: avg_time_amendment_signed_by_client {
    type: average
    value_format: "0.00"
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
}
