view: fact_eor_deposit_accruals {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_eor.fact_eor_deposit_accruals
    -- if prod -- analytics.dbt_eor.fact_eor_deposit_accruals
    ;;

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

  dimension: deposit_accrual_id {
    type: number
    sql: ${TABLE}."DEPOSIT_ACCRUAL_ID" ;;
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: months_left {
    type: number
    sql: ${TABLE}."MONTHS_LEFT" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: total {
    type: number
    sql: ${TABLE}."TOTAL" ;;
  }

  dimension: total_months {
    type: number
    sql: ${TABLE}."TOTAL_MONTHS" ;;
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
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
