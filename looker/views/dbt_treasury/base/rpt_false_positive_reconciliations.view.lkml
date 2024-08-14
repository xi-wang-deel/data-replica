view: rpt_false_positive_reconciliations {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_treasury.rpt_false_positive_reconciliations
    -- if prod -- analytics.dbt_treasury.rpt_false_positive_reconciliations
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date: 2024-01-17;;
## Updated date: 2024-01-17;;
## Description:'Model to list all cases of false positive reconcilitions - transactions that are reconciled with errors';;

#}

##################
#------SETS------#
##################

#{

#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: false_positive_reconciliation_id {
    type: number
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.false_positive_reconciliation_id ;;
    description: "PK"
  }

  dimension: id {
    type: number
    sql: ${TABLE}.id ;;
    description: "financial_transaction_id or buyer_tms_transaction_id, identifiable by id_type"
  }

  dimension: financial_account_id {
    type: number
    sql: ${TABLE}.financial_account_id ;;
    description: "Unique identifier of each TMS financial account"
  }

  dimension: financial_transaction_id {
    type: number
    sql: ${TABLE}.financial_transaction_id ;;
    description: "Unique identifier of each TMS financial transaction"
  }

  dimension: id_type {
    type: string
    sql: ${TABLE}.id_type ;;
    description: "financial_transaction_id or buyer_tms_transaction_id tag for id field"
  }

  dimension: provider {
    type: string
    sql: ${TABLE}.provider ;;
    description: "Shows the provider name"
  }

  dimension: false_positive_type {
    type: string
    sql: ${TABLE}.false_positive_type ;;
    description: "Tag classifying what is the false positive type"
  }

  dimension: usd_amount {
    type: number
    sql: ${TABLE}.usd_amount ;;
    value_format_name: decimal_1
    description: "TMS usd_amount or buyer_tms_transaction_id (intercompany)"
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "TMS created_at or buyer_created_at (Intercompany)"
  }
#}

##################
#----MEASURES----#
##################

#{
    measure: count {
      hidden: yes
      type: count
    }

#}

}
