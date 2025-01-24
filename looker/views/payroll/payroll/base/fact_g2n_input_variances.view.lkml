view: fact_g2n_input_variances {
  sql_table_name:
  -- if dev -- dev_analytics.payroll.fact_g2n_input_variances
  -- if prod -- analytics.payroll.fact_g2n_input_variances
  ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 05/02/24;;
## Updated date: 05/02/24;;
## Description: Explore with all attempt records for EOR Deel G2N generation, which can be successful or not;;

#}

##################
#------SETS------#
##################

##################
#---DIMENSIONS---#
##################

  dimension: category {
    type: string
    sql: ${TABLE}."CATEGORY" ;;
  }
  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }
  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: difference {
    type: number
    sql: ${TABLE}."DIFFERENCE" ;;
  }
  dimension: employee_status {
    type: string
    sql: ${TABLE}."EMPLOYEE_STATUS" ;;
  }
  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }
  dimension: g2n_input_variance_id {
    type: string
    sql: ${TABLE}."G2N_INPUT_VARIANCE_ID" ;;
  }
  dimension: g2n_report_id {
    type: number
    sql: ${TABLE}."G2N_REPORT_ID" ;;
  }
  dimension: g2n_value {
    type: number
    sql: ${TABLE}."G2N_VALUE" ;;
  }
  dimension: input_value {
    type: number
    sql: ${TABLE}."INPUT_VALUE" ;;
  }
  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}."PAYROLL_EVENT_ID" ;;
  }
  dimension: percentual_difference {
    type: number
    sql: ${TABLE}."PERCENTUAL_DIFFERENCE" ;;
  }
  dimension: sub_category {
    type: string
    sql: ${TABLE}."SUB_CATEGORY" ;;
  }
  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

##################
#---MEASURES---#
##################

  measure: count {
    type: count
  }
}
