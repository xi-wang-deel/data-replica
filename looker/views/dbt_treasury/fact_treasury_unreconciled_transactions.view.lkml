view: fact_treasury_unreconciled_transactions {
  sql_table_name: "DBT_TREASURY"."FACT_TREASURY_UNRECONCILED_TRANSACTIONS"
    ;;


  ################
  #---  SETS  ---#
  ################

  set: detail {
    fields: [
      financial_account_id,
      reconciliation_id,
      financial_transaction_id,
      creator_type,
      treasury_account_name,
      is_reconciled,
      date_time_date,
      created_at_date
    ]
  }

  ######################
  #---  dimensions  ---#
  ######################


  dimension: surrogate_key {
    type: string
    primary_key: yes
    sql: ${TABLE}."SURROGATE_KEY" ;;
  }

  dimension: financial_account_id  {
    type: string
    sql: ${TABLE}."FINANCIAL_ACCOUNT_ID" ;;
  }

  dimension: reconciliation_id  {
    type: string
    sql: ${TABLE}."RECONCILIATION_ID" ;;
  }

  dimension: financial_transaction_id {
    type: string
    sql: ${TABLE}."FINANCIAL_TRANSACTION_ID" ;;
  }

  dimension: creator_type {
    type: string
    sql: ${TABLE}."CREATOR_TYPE" ;;
  }

  dimension: treasury_account_name {
    type: string
    sql: ${TABLE}."TREASURY_ACCOUNT_NAME" ;;
  }

  dimension: is_reconciled  {
    type: yesno
    sql: ${TABLE}."IS_RECONCILED" ;;
  }

  dimension_group: date_time  {
    type: time
    label: "Ref"
    description: "Reference date of the table date spine"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."DATE_TIME" ;;
  }

  dimension_group: created_at {
    type: time
    description: "Transaction Created At"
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

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: count_reconciled_transactions {
    type: sum
    description: "Count of reconciled transactions (is_reconciled = true)"
    sql: iff(${is_reconciled} = 'Yes',1,0) ;;
    drill_fields: [detail*]
  }

  measure: percentage_reconciled_transactions {
    type: number
    value_format_name: percent_1
    description: "Percentage of reconciled transactions (count_reconciled_transactions / Total)"
    sql: ${count_reconciled_transactions}/${count} ;;
    drill_fields: [detail*]
  }

  measure: count_unreconciled_transactions {
    type: sum
    description: "Count of unreconciled transactions (is_reconciled = false)"
    sql: iff(${is_reconciled} = 'No',1,0) ;;
    drill_fields: [detail*]
  }

  measure: percentage_unreconciled_transactions {
    type: number
    value_format_name: percent_1
    description: "Percentage of unreconciled transactions (count_unreconciled_transactions / Total)"
    sql: ${count_unreconciled_transactions}/${count} ;;
    drill_fields: [detail*]
  }
}
