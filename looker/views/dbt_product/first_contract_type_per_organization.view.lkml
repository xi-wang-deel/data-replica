view: first_contract_type_per_organization {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.first_contract_type_per_organization
    -- if prod -- analytics.dbt_product.first_contract_type_per_organization
    ;;

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension_group: benefits_first_contract {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."BENEFITS_FIRST_CONTRACT_AT" ;;
  }

  dimension_group: engage_first_contract {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."ENGAGE_FIRST_CONTRACT_AT" ;;
  }


  dimension_group: eor_first_contract {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."EOR_FIRST_CONTRACT_AT" ;;
  }

  dimension_group: first_contract_created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."FIRST_CONTRACT_CREATED" ;;
  }

  dimension_group: gp_activated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."GP_ACTIVATED_AT" ;;
  }

  dimension_group: gp_first_contract {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."GP_FIRST_CONTRACT_AT" ;;
  }

  dimension_group: hofy_first_contract {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."HOFY_FIRST_CONTRACT_AT" ;;
  }

  dimension_group: hris_activated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."HRIS_ACTIVATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: hris_first_contract {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."HRIS_FIRST_CONTRACT_AT" ;;
  }

  dimension_group: ic_first_contract {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."IC_FIRST_CONTRACT_AT" ;;
  }

  dimension_group: peo_first_contract {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."PEO_FIRST_CONTRACT_AT" ;;
  }

  dimension_group: shield_first_contract {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."SHIELD_FIRST_CONTRACT_AT" ;;
  }

  dimension_group: duration_from_hris_enabled_to_first_contract {
    type: duration
    intervals: [hour, day]
    sql_start: ${hris_activated_date} ;;
    sql_end: ${hris_first_contract_date};;
  }

  dimension_group: duration_from_gp_enabled_to_first_contract {
    type: duration
    intervals: [hour, day]
    sql_start: ${hris_activated_date} ;;
    sql_end: ${hris_first_contract_date};;
  }

#### MEASURES ####

  measure: count {
    type: count
  }

  measure: avg_days_to_create_hris_first_contract{
    type: average
    sql: ${days_duration_from_hris_enabled_to_first_contract} ;;
    value_format: "0."
    description: "On average how many days does it take for clients to create a hris contract after enabling hris"
  }

  measure: avg_days_to_create_gp_first_contract{
    type: average
    sql: ${days_duration_from_gp_enabled_to_first_contract} ;;
    value_format: "0."
    description: "On average how many days does it take for clients to create a gp contract after enabling gp"
  }
}
