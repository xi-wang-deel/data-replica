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

  dimension: reversal_transaction_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.reversal_transaction_id ;;
    description: "Netsuite transaction_id that pairs the reversal"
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

  dimension: parent_account_number {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.parent_account_number ;;
    description: ""
  }

  dimension: subsidiary_name {
    type: string
    group_label: " Subsidiary"
    sql: ${TABLE}.transaction_subsidiary_name ;;
    description: "Name of the subsidiary "
  }

  dimension: transaction_subsidiary_name {
    type: string
    group_label: " Subsidiary"
    sql: ${TABLE}.transaction_subsidiary_name ;;
    description: "Name of the subsidiary where the transaction was recorded"
  }

  dimension: transaction_subsidiary_full_name {
    type: string
    group_label: " Subsidiary"
    sql: ${TABLE}.transaction_subsidiary_full_name ;;
    description: "Full name of the subsidiary where the transaction was recorded"
  }

  dimension: account_subsidiary_name {
    type: string
    group_label: " Subsidiary"
    sql: ${TABLE}.account_subsidiary_name ;;
    description: "Name of the subsidiary the account is linked to"
  }

  dimension: account_subsidiary_full_name {
    type: string
    group_label: " Subsidiary"
    sql: ${TABLE}.account_subsidiary_full_name ;;
    description: "Full name of the subsidiary the account is linked to"
  }

  dimension: account_number {
    type: string
    sql: coalesce(${TABLE}.account_number, '-1') ;;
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

  dimension: vendor_entity_name {
    type: string
    sql: ${TABLE}.vendor_entity_name ;;
    description: "Transaction line vendor entity name"
  }

  dimension: usd_amount {
    type: number
    value_format_name: usd
    sql: ${TABLE}.usd_amount ;;
    label: "USD Amount"
    description: "Amount for the transaction in USD"
  }

  dimension: lc_amount {
    type: number
    value_format_name: usd
    sql: ${TABLE}.lc_amount ;;
    description: "Amount for the transaction in the local currency"
  }

  dimension: subsidiary_currency_amount {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.subsidiary_currency_amount ;;
    label: "Subsidiary Currency Amount"
    description: "Amount in Subsidiary Currency"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Symbol of the local currency"
  }

  dimension: subsidiary_currency {
    type: string
    sql: ${TABLE}.subsidiary_currency ;;
    description: "Symbol of the subsidiary currency"
  }

  dimension: account_category {
    type: string
    sql: ${TABLE}.account_category ;;
    description: "Netsuite account category"
  }

  dimension: memo {
    type: string
    sql: ${TABLE}.transaction_line_memo ;;
    description: "Memo"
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
