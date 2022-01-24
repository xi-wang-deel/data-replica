view: dim_employee_bank_info {
  sql_table_name: "DBT_POSTGRES_RDS"."DIM_EMPLOYEE_BANK_INFO"
    ;;

  dimension: account_number {
    type: string
    sql: ${TABLE}."ACCOUNT_NUMBER" ;;
  }

  dimension: account_type {
    type: string
    sql: ${TABLE}."ACCOUNT_TYPE" ;;
  }

  dimension: ach_routing_number {
    type: string
    sql: ${TABLE}."ACH_ROUTING_NUMBER" ;;
  }

  dimension: bank_code {
    type: string
    sql: ${TABLE}."BANK_CODE" ;;
  }

  dimension: bank_code_bic_swift {
    type: string
    sql: ${TABLE}."BANK_CODE_BIC_SWIFT" ;;
  }

  dimension: bank_name {
    type: string
    sql: ${TABLE}."BANK_NAME" ;;
  }

  dimension: bic {
    type: string
    sql: ${TABLE}."BIC" ;;
  }

  dimension: bsb_code {
    type: string
    sql: ${TABLE}."BSB_CODE" ;;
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

  dimension: email {
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }

  dimension: employee_bank_info_id {
    type: number
    sql: ${TABLE}."EMPLOYEE_BANK_INFO_ID" ;;
    primary_key: yes
  }

  dimension: employee_profile_id {
    type: number
    sql: ${TABLE}."EMPLOYEE_PROFILE_ID" ;;
  }

  dimension: iban {
    type: string
    sql: ${TABLE}."IBAN" ;;
  }

  dimension: iban_account_number {
    type: string
    sql: ${TABLE}."IBAN_ACCOUNT_NUMBER" ;;
  }

  dimension: ifsc_bank_branch {
    type: string
    sql: ${TABLE}."IFSC_BANK_BRANCH" ;;
  }

  dimension: ifsc_code {
    type: string
    sql: ${TABLE}."IFSC_CODE" ;;
  }

  dimension: recipients_bank_name_bic_swift {
    type: string
    sql: ${TABLE}."RECIPIENTS_BANK_NAME_BIC_SWIFT" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: swift_bic_code {
    type: string
    sql: ${TABLE}."SWIFT_BIC_CODE" ;;
  }

  dimension: transit_number {
    type: string
    sql: ${TABLE}."TRANSIT_NUMBER" ;;
  }

  dimension: uk_sort_code {
    type: string
    sql: ${TABLE}."UK_SORT_CODE" ;;
  }

   dimension: payload {
    type: string
    sql: ${TABLE}."PAYLOAD" ;;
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  measure: count {
    type: count
    drill_fields: [bank_name]
  }
}
