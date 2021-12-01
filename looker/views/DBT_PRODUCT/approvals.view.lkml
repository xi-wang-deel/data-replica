view: approvals {
  sql_table_name: "DBT_PRODUCT"."APPROVALS"
    ;;

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: count_approved_items {
    type: number
    sql: ${TABLE}."COUNT_APPROVED_ITEMS" ;;
  }

  dimension: count_clients {
    type: number
    sql: ${TABLE}."COUNT_CLIENTS" ;;
  }

  dimension: total_items {
    type: number
    sql: ${TABLE}."TOTAL_ITEMS" ;;
  }

  dimension: count_declined_items {
    type: number
    sql: ${TABLE}."COUNT_DECLINED_ITEMS" ;;
  }

  dimension: count_not_payable_items {
    type: number
    sql: ${TABLE}."COUNT_NOT_PAYABLE_ITEMS" ;;
  }

  dimension: count_overdue_invoices {
    type: number
    sql: ${TABLE}."COUNT_OVERDUE_INVOICES" ;;
  }

  dimension: count_paid_items {
    type: number
    sql: ${TABLE}."COUNT_PAID_ITEMS" ;;
  }

  dimension: count_processing_items {
    type: number
    sql: ${TABLE}."COUNT_PROCESSING_ITEMS" ;;
  }

  dimension_group: created {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension_group: current_status {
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
    sql: CAST(${TABLE}."CURRENT_STATUS_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: current_status_name {
    type: string
    sql: ${TABLE}."CURRENT_STATUS_NAME" ;;
  }

  dimension: daydiff_pending_to_approved {
    type: number
    sql: ${TABLE}."DAYDIFF_PENDING_TO_APPROVED" ;;
  }

  dimension: daydiff_pending_to_declined {
    type: number
    sql: ${TABLE}."DAYDIFF_PENDING_TO_DECLINED" ;;
  }

  dimension_group: dbt_valid_to {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."DBT_VALID_TO" ;;
  }

  dimension: hourly_report_id {
    type: number
    sql: ${TABLE}."HOURLY_REPORT_ID" ;;
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: last_organization_id {
    type: number
    sql: ${TABLE}."LAST_ORGANIZATION_ID" ;;
  }

  dimension: mass_approve {
    type: string
    sql: ${TABLE}."MASS_APPROVE" ;;
  }

  dimension: payment_cycle_id {
    type: number
    sql: ${TABLE}."PAYMENT_CYCLE_ID" ;;
  }

  dimension_group: previous_status {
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
    sql: CAST(${TABLE}."PREVIOUS_STATUS_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: previous_status_name {
    type: string
    sql: ${TABLE}."PREVIOUS_STATUS_NAME" ;;
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}."PROFILE_TYPE" ;;
  }

  dimension_group: reviewed {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."REVIEWED_AT" ;;
  }

  dimension: reviewer_profile_id {
    type: number
    sql: ${TABLE}."REVIEWER_PROFILE_ID" ;;
  }

  ####################
  # Custom Measures ##
  ####################

  measure: approved_items {
    type: sum
    sql:  ${count_approved_items} ;;
    drill_fields: [current_status_name, previous_status_name, current_status_date, created_date]
  }
  measure: declined_items {
    type: sum
    sql:  ${count_declined_items} ;;
    drill_fields: [current_status_name, previous_status_name, current_status_date, created_date]
  }
  measure: overdue_invoices {
    type: sum
    sql:  ${count_overdue_invoices} ;;
    drill_fields: [current_status_name, previous_status_name, current_status_date, created_date]
  }
  measure: total_clients {
    type: sum
    sql:  ${count_clients} ;;
    drill_fields: [current_status_name, previous_status_name, current_status_date, created_date]
  }

  measure: overall_items {
    type: sum
    sql:  ${total_items} ;;
    drill_fields: [current_status_name, previous_status_name, current_status_date, created_date]
  }
  measure: total_organizations {
    type: count_distinct
    sql:  ${last_organization_id} ;;
    drill_fields: [current_status_name, previous_status_name, current_status_date, created_date]
  }

  measure: mass_approve_orgs {
    type: count_distinct
    sql:  CASE WHEN ${mass_approve} is not null THEN ${last_organization_id} end ;;
    drill_fields: [current_status_name, previous_status_name, current_status_date, created_date]
  }

  measure: non_mass_approve_orgs {
    type: count_distinct
    sql:  CASE WHEN ${mass_approve} is null THEN ${last_organization_id} end ;;
    drill_fields: [current_status_name, previous_status_name, current_status_date, created_date]
  }

  measure: pending_items {
    type: sum
    sql:  CASE WHEN ${current_status_name} = 'pending' THEN ${total_items} end ;;
    drill_fields: [current_status_name, previous_status_name, current_status_date, created_date]
  }

  measure: days_pending_to_approved {
    type: average
    value_format: "0.0"
    sql:  ${daydiff_pending_to_approved} ;;
    drill_fields: [current_status_name, previous_status_name, current_status_date, created_date]
  }

  measure: days_pending_to_declined {
    type: average
    value_format: "0.0"
    sql:  ${daydiff_pending_to_declined} ;;
    drill_fields: [current_status_name, previous_status_name, current_status_date, created_date]
  }

  measure: count {
    type: count
    drill_fields: [current_status_name, previous_status_name, current_status_date, created_date]
  }
}
