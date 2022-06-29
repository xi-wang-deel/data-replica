view: dim_eors {
  sql_table_name: "DBT_EOR"."DIM_EORS"
    ;;

  dimension: billing_legal_entity_id {
    type: number
    sql: ${TABLE}."BILLING_LEGAL_ENTITY_ID" ;;
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }

  dimension: eor_email {
    type: string
    sql: ${TABLE}."EOR_EMAIL" ;;
  }

  dimension: eor_id {
    type: number
    sql: ${TABLE}."EOR_ID" ;;
    primary_key: yes
  }

  dimension: eor_legal_name {
    type: string
    sql: ${TABLE}."EOR_LEGAL_NAME" ;;
  }

  dimension: eor_name {
    type: string
    sql: ${TABLE}."EOR_NAME" ;;
  }

  dimension: eor_profile_id {
    type: number
    sql: ${TABLE}."EOR_PROFILE_ID" ;;
  }

  dimension: eor_taxdata_id {
    type: number
    sql: ${TABLE}."EOR_TAXDATA_ID" ;;
  }

  dimension: eor_type {
    type: string
    sql: ${TABLE}."EOR_TYPE" ;;
  }

  dimension: first_payroll_end {
    type: number
    sql: ${TABLE}."FIRST_PAYROLL_END" ;;
  }

  dimension: first_payroll_lock {
    type: number
    sql: ${TABLE}."FIRST_PAYROLL_LOCK" ;;
  }

  dimension: has_health_insurance {
    type: string
    sql: ${TABLE}."HAS_HEALTH_INSURANCE" ;;
  }

  dimension: has_work_visa {
    type: yesno
    sql: ${TABLE}."HAS_WORK_VISA" ;;
  }

  dimension: icp_id {
    type: number
    sql: ${TABLE}."ICP_ID" ;;
  }

  dimension: is_affiliate {
    type: yesno
    sql: ${TABLE}."IS_AFFILIATE" ;;
  }

  dimension: is_deel {
    type: yesno
    sql: ${TABLE}."IS_DEEL" ;;
  }

  dimension: is_deposit_accrual_enabled {
    type: yesno
    sql: ${TABLE}."IS_DEPOSIT_ACCRUAL_ENABLED" ;;
  }

  dimension: is_enabled {
    type: yesno
    sql: ${TABLE}."IS_ENABLED" ;;
  }

  dimension: is_internal {
    type: yesno
    sql: ${TABLE}."IS_INTERNAL" ;;
  }

  dimension: is_invoice_breakdown_enabled {
    type: yesno
    sql: ${TABLE}."IS_INVOICE_BREAKDOWN_ENABLED" ;;
  }

  dimension: last_health_provider_id {
    type: number
    sql: ${TABLE}."LAST_HEALTH_PROVIDER_ID" ;;
  }

  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}."LEGAL_ENTITY_ID" ;;
  }

  dimension: original_eor_management_commission {
    type: number
    sql: ${TABLE}."ORIGINAL_EOR_MANAGEMENT_COMMISSION" ;;
  }

  dimension: pay_day {
    type: number
    sql: ${TABLE}."PAY_DAY" ;;
  }

  dimension: pay_day_type {
    type: string
    sql: ${TABLE}."PAY_DAY_TYPE" ;;
  }

  dimension: payment_due_day {
    type: number
    sql: ${TABLE}."PAYMENT_DUE_DAY" ;;
  }

  dimension: payroll_cycle_type {
    type: string
    sql: ${TABLE}."PAYROLL_CYCLE_TYPE" ;;
  }

  dimension: quote_currency {
    type: string
    sql: ${TABLE}."QUOTE_CURRENCY" ;;
  }

  dimension: second_payroll_lock {
    type: number
    sql: ${TABLE}."SECOND_PAYROLL_LOCK" ;;
  }

  dimension: team_id {
    type: number
    sql: ${TABLE}."TEAM_ID" ;;
  }

  dimension: core_ops_country_owner_name {
    type: string
    sql: ${TABLE}."CORE_OPS_COUNTRY_OWNER_NAME" ;;
  }

  dimension: core_ops_country_owner_email {
    type: string
    sql: ${TABLE}."CORE_OPS_COUNTRY_OWNER_EMAIL" ;;
  }

  measure: count {
    type: count
    drill_fields: [eor_legal_name, eor_name]
  }
}
