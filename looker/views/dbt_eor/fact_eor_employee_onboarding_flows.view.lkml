view: fact_eor_employee_onboarding_flows {
  sql_table_name: "DBT_EOR"."FACT_EOR_EMPLOYEE_ONBOARDING_FLOWS"
    ;;

  dimension: awaiting_countersign_affiliate_status {
    type: string
    sql: ${TABLE}."AWAITING_COUNTERSIGN_AFFILIATE_STATUS" ;;
  }

  dimension: awaiting_countersign_bank_details_status {
    type: string
    sql: ${TABLE}."AWAITING_COUNTERSIGN_BANK_DETAILS_STATUS" ;;
  }

  dimension: awaiting_countersign_deposit_status {
    type: string
    sql: ${TABLE}."AWAITING_COUNTERSIGN_DEPOSIT_STATUS" ;;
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
    sql: ${TABLE}.CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: current_step {
    type: string
    sql: ${TABLE}."CURRENT_STEP" ;;
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: is_completed {
    type: string
    sql: ${TABLE}."IS_COMPLETED" ;;
  }

  dimension: onboarding_compliance_docs_status {
    type: string
    sql: ${TABLE}."ONBOARDING_COMPLIANCE_DOCS_STATUS" ;;
  }

  dimension: onboarding_ea_additional_details_status {
    type: string
    sql: ${TABLE}."ONBOARDING_EA_ADDITIONAL_DETAILS_STATUS" ;;
  }

  dimension: onboarding_ea_general_status {
    type: string
    sql: ${TABLE}."ONBOARDING_EA_GENERAL_STATUS" ;;
  }

  dimension: onboarding_ea_signing_status {
    type: string
    sql: ${TABLE}."ONBOARDING_EA_SIGNING_STATUS" ;;
  }

  dimension: onboarding_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."ONBOARDING_ID" ;;
  }

  dimension: onboarding_payroll_and_compliance_details_status {
    type: string
    sql: ${TABLE}."ONBOARDING_PAYROLL_AND_COMPLIANCE_DETAILS_STATUS" ;;
  }

  dimension: onboarding_work_eligibility_status {
    type: string
    sql: ${TABLE}."ONBOARDING_WORK_ELIGIBILITY_STATUS" ;;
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
    sql: ${TABLE}.CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
