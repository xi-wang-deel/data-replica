view: fact_eor_contract_benefits {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_eor.fact_eor_contract_benefits
    -- if prod -- analytics.dbt_eor.fact_eor_contract_benefits
    ;;

  dimension: client_contribution_total {
    type: number
    sql: ${TABLE}."CLIENT_CONTRIBUTION_TOTAL" ;;
  }

  dimension: client_contribution_type {
    type: string
    sql: ${TABLE}."CLIENT_CONTRIBUTION_TYPE" ;;
  }

  dimension: client_selected_plan_id {
    type: number
    sql: ${TABLE}."CLIENT_SELECTED_PLAN_ID" ;;
  }

  dimension: client_selected_provider_id {
    type: number
    sql: ${TABLE}."CLIENT_SELECTED_PROVIDER_ID" ;;
  }

  dimension: client_selection_monthly_cost {
    type: number
    sql: ${TABLE}."CLIENT_SELECTION_MONTHLY_COST" ;;
  }

  dimension: cover_all {
    type: yesno
    sql: ${TABLE}."COVER_ALL" ;;
  }

  dimension: cover_dependents {
    type: yesno
    sql: ${TABLE}."COVER_DEPENDENTS" ;;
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

  dimension: employee_selected_plan_id {
    type: number
    sql: ${TABLE}."EMPLOYEE_SELECTED_PLAN_ID" ;;
  }

  dimension: employee_selected_provider_id {
    type: number
    sql: ${TABLE}."EMPLOYEE_SELECTED_PROVIDER_ID" ;;
  }

  dimension: employee_selection_monthly_cost {
    type: number
    sql: ${TABLE}."EMPLOYEE_SELECTION_MONTHLY_COST" ;;
  }

  dimension_group: ended {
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
    sql: CAST(${TABLE}."ENDED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: eor_contract_benefit_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_BENEFIT_ID" ;;
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: final_client_contribution {
    type: number
    sql: ${TABLE}."FINAL_CLIENT_CONTRIBUTION" ;;
  }

  dimension: final_employee_contribution {
    type: number
    sql: ${TABLE}."FINAL_EMPLOYEE_CONTRIBUTION" ;;
  }

  dimension_group: last_ingest {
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
    sql: CAST(${TABLE}."LAST_INGEST_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: number_of_dependents {
    type: number
    sql: ${TABLE}."NUMBER_OF_DEPENDENTS" ;;
  }

  dimension_group: offered {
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
    sql: CAST(${TABLE}."OFFERED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: offered_by_client {
    type: yesno
    sql: ${TABLE}."OFFERED_BY_CLIENT" ;;
  }

  dimension: registration_number {
    type: string
    sql: ${TABLE}."REGISTRATION_NUMBER" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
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
    drill_fields: []
  }
}
