view: fact_treasury_unreconciled_transactions {
  sql_table_name: "DBT_TREASURY"."FACT_TREASURY_UNRECONCILED_TRANSACTIONS"
    ;;

  dimension: deel_platform_id {
    type: number
    sql: ${TABLE}."DEEL_PLATFORM_ID" ;;
  }

  dimension: deel_platform_type {
    type: string
    sql: ${TABLE}."DEEL_PLATFORM_TYPE" ;;
  }

  dimension_group: delayed {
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
    sql: ${TABLE}."DELAYED_DATE" ;;
  }

  dimension: external_financial_account_id {
    type: number
    sql: ${TABLE}."EXTERNAL_FINANCIAL_ACCOUNT_ID" ;;
  }

  dimension: is_reconciled {
    type: yesno
    sql: ${TABLE}."IS_RECONCILED" ;;
  }

  dimension: reconciliation_id {
    type: number
    sql: ${TABLE}."RECONCILIATION_ID" ;;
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
    sql: ${TABLE}."UPDATED_DATE" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }

  measure: count_reconciled_transactions {
    type: sum
    sql: iff(${is_reconciled} = 'Yes',1,0) ;;
  }

  measure: percentage_reconciled_transactions {
    type: number
    value_format_name: percent_1
    sql: ${count_reconciled_transactions}/${count} ;;
  }
}
