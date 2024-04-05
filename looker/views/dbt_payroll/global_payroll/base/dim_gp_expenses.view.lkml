view: dim_gp_expenses {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payroll.dim_gp_expenses
    -- if prod -- analytics.dbt_payroll.dim_gp_expenses
    ;;

  dimension: approved_amount_in_entity_currency {
    type: number
    sql: ${TABLE}."APPROVED_AMOUNT_IN_ENTITY_CURRENCY" ;;
  }
  dimension: approved_category_id {
    type: string
    sql: ${TABLE}."APPROVED_CATEGORY_ID" ;;
  }
  dimension: client_legal_entity_id {
    type: number
    sql: ${TABLE}."CLIENT_LEGAL_ENTITY_ID" ;;
  }
  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }
  dimension: contract_oid {
    type: number
    sql: ${TABLE}."CONTRACT_OID" ;;
  }
  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }
  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: decided {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."DECIDED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: decided_by_profile_id {
    type: number
    sql: ${TABLE}."DECIDED_BY_PROFILE_ID" ;;
  }
  dimension: decision_reason {
    type: string
    sql: ${TABLE}."DECISION_REASON" ;;
  }
  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }
  dimension: expense_category_id {
    type: string
    sql: ${TABLE}."EXPENSE_CATEGORY_ID" ;;
  }
  dimension: expense_request_id {
    type: number
    sql: ${TABLE}."EXPENSE_REQUEST_ID" ;;
  }
  dimension: is_business_expense {
    type: yesno
    sql: ${TABLE}."IS_BUSINESS_EXPENSE" ;;
  }
  dimension: last_organization_id {
    type: number
    sql: ${TABLE}."LAST_ORGANIZATION_ID" ;;
  }
  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }
  dimension: payroll_cycle_reference {
    type: string
    sql: ${TABLE}."PAYROLL_CYCLE_REFERENCE" ;;
  }
  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}."PAYROLL_EVENT_ID" ;;
  }
  dimension: public_id {
    type: string
    sql: ${TABLE}."PUBLIC_ID" ;;
  }
  dimension: receipt_amount {
    type: number
    sql: ${TABLE}."RECEIPT_AMOUNT" ;;
  }
  dimension: receipt_amount_in_entity_currency {
    type: number
    sql: ${TABLE}."RECEIPT_AMOUNT_IN_ENTITY_CURRENCY" ;;
  }
  dimension: receipt_currency {
    type: string
    sql: ${TABLE}."RECEIPT_CURRENCY" ;;
  }
  dimension_group: receipt {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."RECEIPT_DATE" AS TIMESTAMP_NTZ) ;;
  }
  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }
  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: vat_amount_in_entity_currency {
    type: number
    sql: ${TABLE}."VAT_AMOUNT_IN_ENTITY_CURRENCY" ;;
  }
  dimension: vat_amount_in_receipt_currency {
    type: number
    sql: ${TABLE}."VAT_AMOUNT_IN_RECEIPT_CURRENCY" ;;
  }
  dimension: vat_rate_percentage {
    type: number
    sql: ${TABLE}."VAT_RATE_PERCENTAGE" ;;
  }
  dimension: vendor_name {
    type: string
    sql: ${TABLE}."VENDOR_NAME" ;;
  }
  measure: count {
    type: count
    drill_fields: [name, vendor_name]
  }
}
