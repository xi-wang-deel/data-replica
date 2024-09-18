view: rpt_netsuite_transaction_lines {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_revenue_reconciliation.rpt_netsuite_transaction_lines
   -- if prod -- analytics.dbt_revenue_reconciliation.rpt_netsuite_transaction_lines
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Thomas Chan ;;
## Created date: 2024-09-11 ;;
## Updated date: 2024-09-11 ;;
## Description: All NetSuite transaction lines. ;;

#}

############
#---SETS---#
############

#{

set: detail {
  fields: [unique_key, transaction_id, journal_entry_id,
            transaction_date, reversal_date,
            account_number, account_name,
            lc_amount, usd_amount, fx_rate, lc_fx_rate]
}

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: number
    sql: ${TABLE}.unique_key ;;
    primary_key: yes
    description: ""
  }

  dimension: account_number {
    type: string
    sql: ${TABLE}.account_number ;;
    description: ""
  }

  dimension: account_description {
    type: string
    sql: ${TABLE}.account_description ;;
    description: ""
  }

  dimension: account_name {
    type: string
    sql: ${TABLE}.account_name ;;
    description: ""
  }

  dimension: account_type {
    type: string
    sql: ${TABLE}.account_type ;;
    description: ""
  }

  dimension: lc_amount {
    type: string
    sql: ${TABLE}.lc_amount ;;
    hidden: yes
    label: "LC Amount"
    value_format_name: usd
    description: ""
  }

  dimension: usd_amount {
    type: string
    sql: ${TABLE}.usd_amount ;;
    hidden: yes
    label: "USD Amount"
    value_format_name: usd
    description: ""
  }

  dimension: fx_rate {
    type: number
    sql: ${TABLE}.fx_rate ;;
    label: "FX Rate"
    value_format: "0.00000"
    description: "FX Rate where USD is the base. E.g. USD Amount * fx_rate = LC Amount."
  }

  dimension: lc_fx_rate {
    type: number
    sql: ${TABLE}.lc_fx_rate ;;
    label: "LC FX Rate"
    value_format: "0.00000"
    description: "Exchange Rate where LC is the base. E.g. LC Amount * fx_rate = USD Amount. This is the original Exchange Rate field in the NetSuite transaction."
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Symbol of the local currency."
  }

  dimension: reconciliation_id {
    type: number
    sql: ${TABLE}.reconciliation_id ;;
    description: ""
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}.invoice_id ;;
    description: ""
  }

  dimension: journal_entry_id {
    type: number
    sql: ${TABLE}.journal_entry_id ;;
    description: ""
  }

  dimension: transaction_id {
    type: number
    sql: ${TABLE}.transaction_id ;;
    description: "NetSuite transaction ID."
  }

  dimension_group: transaction {
    type: time
    timeframes: [
      date,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.transaction_date ;;
    description: "NetSuite transaction date."
  }

  dimension_group: reversal {
    type: time
    timeframes: [
      date,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reversal_date ;;
    description: ""
  }

#}

##################
#--- MEASURES ---#
##################

#{

  measure: sum_lc_amount {
    type: sum
    sql: ${lc_amount} ;;
    label: "LC Amount"
    value_format_name: usd
    description: "Sum of Amount in Local Currency."
    drill_fields: [detail*]
  }

  measure: sum_usd_amount {
    type: sum
    sql: ${usd_amount} ;;
    label: "USD Amount"
    value_format_name: usd
    description: "Sum of Amount in USD"
    drill_fields: [detail*]
  }

#}


}
