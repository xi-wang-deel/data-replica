view: fact_last_treasury_balance_per_day {
  sql_table_name: "DBT_TREASURY"."FACT_LAST_TREASURY_BALANCE_PER_DAY"
    ;;

  dimension: balance_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."BALANCE_ID" ;;
  }

  dimension_group: last_balance_created_at {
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

  dimension_group: created {
    label: "Balance Date"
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
    sql: CAST(${TABLE}."DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: creator_email {
    type: string
    sql: ${TABLE}."CREATOR_EMAIL" ;;
  }

  dimension: creator_type {
    type: string
    sql: ${TABLE}."CREATOR_TYPE" ;;
  }

  dimension: financial_account_id {
    type: string
    sql: ${TABLE}."FINANCIAL_ACCOUNT_ID" ;;
  }

  dimension: balances {
    type: number
    sql: ${TABLE}."BALANCE" ;;
  }

  dimension: usd_balances {
    type: number
    sql: ${TABLE}."BALANCE_USD" ;;
  }

  dimension: provider {
    type: string
    sql: ${TABLE}."PROVIDER" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: fx_rate {
    type: string
    sql: ${TABLE}."FX_RATE" ;;
  }

  dimension: balance_monthly_phase {
    type: string
    sql: ${TABLE}."BALANCE_MONTHLY_PHASE" ;;
  }

  ########## MEASURES ##################

  measure: balance {
    type: sum
    value_format:"#,##0.00"
    sql: ${TABLE}."BALANCE" ;;
  }

  measure: usd_balance {
    type: sum
    value_format:"#,##0.00"
    sql: ${TABLE}."BALANCE_USD" ;;
  }

  measure: count {
    type: count
    drill_fields: [creator_type, creator_email, balance]
  }

  ########## CUSTOM MEASURES ##################

  measure: sum_investment_accounts {
    type: number
    sql: case
         when  ${financial_account.account_use} in ('Savings')
               then sum(${usd_balances})
         else 0
         end;;
  }

  measure: sum_client_money {
    type: number
    sql: case
         when  ${financial_account.account_use} in ('PSP')
               then sum(${usd_balances})
         else 0
         end;;
  }

  measure: start_balance {
    type: sum
    value_format:"#,##0.00"
    sql: ${TABLE}."BALANCE" ;;
    filters: {
      field: balance_monthly_phase
      value: "First"
    }
  }

  measure: start_balance_usd {
    type: sum
    value_format:"#,##0.00"
    sql: ${TABLE}."BALANCE_USD" ;;
    filters: {
      field: balance_monthly_phase
      value: "First"
    }
  }

  measure: end_balance {
    type: sum
    value_format:"#,##0.00"
    sql: ${TABLE}."BALANCE" ;;
    filters: {
      field: balance_monthly_phase
      value: "Last"
    }
  }

  measure: end_balance_usd {
    type: sum
    value_format:"#,##0.00"
    sql: ${TABLE}."BALANCE_USD" ;;
    filters: {
      field: balance_monthly_phase
      value: "Last"
    }
  }

  measure: delta_balance {
    type: number
    value_format:"#,##0.00"
    sql: ifnull(${end_balance} -${start_balance},0) ;;
  }

  measure: delta_balance_usd {
    type: number
    value_format:"#,##0.00"
    sql: ifnull(${end_balance_usd} -${start_balance_usd},0) ;;

  }


}
