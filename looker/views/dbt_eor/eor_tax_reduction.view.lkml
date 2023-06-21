view: eor_tax_reduction {
  sql_table_name: "DBT_DEEL_EOR_EXPERIENCE"."EOR_TAX_REDUCTION"
    ;;

  dimension: application_status {
    type: string
    sql: ${TABLE}."APPLICATION_STATUS" ;;
  }

  dimension_group: application_status_updated {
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
    sql: ${TABLE}."APPLICATION_STATUS_UPDATED_AT" ;;
  }

  dimension_group: client_confirmed {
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
    sql: ${TABLE}."CLIENT_CONFIRMED_AT" ;;
  }

  dimension: client_confirmed_data {
    type: string
    sql: ${TABLE}."CLIENT_CONFIRMED_DATA" ;;
  }

  dimension: client_status {
    type: string
    sql: ${TABLE}."CLIENT_STATUS" ;;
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
    sql: ${TABLE}."DELETED_AT" ;;
  }

  dimension_group: email_sent {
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
    sql: ${TABLE}."EMAIL_SENT_AT" ;;
  }

  dimension_group: employee_confirmed {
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
    sql: ${TABLE}."EMPLOYEE_CONFIRMED_AT" ;;
  }

  dimension: employee_status {
    type: string
    sql: ${TABLE}."EMPLOYEE_STATUS" ;;
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: has_client_confirmed {
    type: yesno
    sql: ${TABLE}."HAS_CLIENT_CONFIRMED" ;;
  }

  dimension: has_employee_confirmed {
    type: yesno
    sql: ${TABLE}."HAS_EMPLOYEE_CONFIRMED" ;;
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension_group: slack_in_progress_sent {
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
    sql: ${TABLE}."SLACK_IN_PROGRESS_SENT_AT" ;;
  }

  dimension_group: slack_sent {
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
    sql: ${TABLE}."SLACK_SENT_AT" ;;
  }

  dimension: tax_reduction_id {
    type: string
    primary_key: yes
    sql: ${TABLE}."TAX_REDUCTION_ID" ;;
  }

  dimension: tax_reduction_rule_id {
    type: string
    sql: ${TABLE}."TAX_REDUCTION_RULE_ID" ;;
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
    sql: ${TABLE}."UPDATED_AT" ;;
  }
}
