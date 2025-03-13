view: balance_sheet_transactions {
  sql_table_name:
   -- if dev -- dev_analytics.accounting.balance_sheet_transactions
   -- if prod -- analytics.accounting.balance_sheet_transactions
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:03/13/25;;
## Updated date:03/13/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate key with unique combination of fields"
  }

  dimension: transaction_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.transaction_id ;;
    description: "NetSuite transaction id"
  }

  dimension: journal_entry_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.journal_entry_id ;;
    description: "NetSuite journal entry id"
  }

  dimension: transaction_type {
    type: string
    sql: ${TABLE}.transaction_type ;;
    description: "Categorize each transaction as:
    je_standard
    je_reversal
    fx_reevaluation_standard
    fx_reevaluation_reversal"
  }

  dimension: subsidiary_name {
    type: string
    sql: ${TABLE}.subsidiary_name ;;
    description: "Name of the subsidiary "
  }

  dimension: account_number {
    type: string
    sql: ${TABLE}.account_number ;;
    description: "NetSuite account number"
  }

  dimension: account_description {
    type: string
    sql: ${TABLE}.account_description ;;
    description: "Netsuite account description"
  }

  dimension: account_name {
    type: string
    sql: ${TABLE}.account_name ;;
    description: "Netsuite account name"
  }

  dimension: account_type {
    type: string
    sql: ${TABLE}.account_type ;;
    description: "Netsuite account type"
  }

  dimension: usd_amount {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.usd_amount ;;
    description: "Amount for the transaction in USD"
  }

  dimension_group: transaction {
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
    sql: ${TABLE}.transaction_date ;;
    description: "Transaction date"
  }

  dimension_group: reversal {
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
    sql: ${TABLE}.reversal_date ;;
    description: "Date the transaction was reversed (stoped impacting the financial reports)"
  }

  dimension_group: posting {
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
    sql: ${TABLE}.posting_date ;;
    description: "Date when transactions are posted in NetSuite, period in which the journal entry (JE) impacts the balance sheet"
  }

#}

}
