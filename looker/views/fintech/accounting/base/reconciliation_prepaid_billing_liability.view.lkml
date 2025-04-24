view: reconciliation_prepaid_billing_liability {
  sql_table_name:
   -- if dev -- dev_analytics.accounting.reconciliation_prepaid_billing_liability
   -- if prod -- analytics.accounting.reconciliation_prepaid_billing_liability
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:04/24/25;;
## Updated date:04/24/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    group_label: " IDs"
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Unique identifier, surrogate of invoice_id and netsuite_journal_entry_id"
  }

  dimension: invoice_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.invoice_id ;;
    description: "Identifier of the invoice from either platform or Netsuite used in the reconciliation"
  }

  dimension: reconciliation_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.reconciliation_id ;;
    description: "Identifier of the reconciliation event related to the invoice"
  }

  dimension: ns_journal_entry_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.ns_journal_entry_id ;;
    description: "Journal entry ID associated with the invoice in Netsuite"
  }

  dimension: ns_transaction_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.ns_transaction_id ;;
    description: "Transaction ID from Netsuite linked to the invoice"
  }

  dimension: source {
    type: string
    sql: ${TABLE}.source ;;
    description: "Source of the record, indicating whether it originated from platform or Netsuite only"
  }

  dimension: ns_external_id_prefix {
    type: string
    sql: ${TABLE}.ns_external_id_prefix ;;
    description: "Prefix from Netsuite external ID used to identify the invoice"
  }

  dimension: match_case_type {
    type: string
    sql: ${TABLE}.match_case_type ;;
    description: "General classification of the match case type (e.g., without issues, with issues, netsuite only)"
  }

  dimension: match_case_subtype {
    type: string
    sql: ${TABLE}.match_case_subtype ;;
    description: "Detailed categorization of how the invoice and its amounts were matched"
  }

  dimension: amount_usd {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.amount_usd ;;
    description: "Amount of the invoice in USD as recorded by the platform"
  }

  dimension: amount_lc {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.amount_lc ;;
    description: "Amount of the invoice in local currency as recorded by the platform"
  }

  dimension: ns_amount_usd {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.ns_amount_usd ;;
    description: "Amount of the invoice in USD as recorded in Netsuite"
  }

  dimension: ns_amount_lc {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.ns_amount_lc ;;
    description: "Amount of the invoice in local currency as recorded in Netsuite"
  }

  dimension: diff_lc {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.diff_lc ;;
    description: "Difference in local currency amount between platform and Netsuite"
  }

  dimension: diff_usd {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.diff_usd ;;
    description: "Difference in USD amount between platform and Netsuite"
  }

  dimension_group: ns_transaction {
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
    sql: ${TABLE}.ns_transaction_date ;;
    description: "Date of the transaction as recorded in Netsuite"
  }

  dimension_group: tms_transaction {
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
    sql: ${TABLE}.tms_transaction_at ;;
    description: "Timestamp when the transaction was recorded in the treasury system"
  }

  dimension_group: ns_posting {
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
    sql: ${TABLE}.ns_posting_date ;;
    description: "Timestamp indicating when the JE was posted"
  }
  dimension_group: paid {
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
    sql: ${TABLE}.paid_at ;;
    description: "Timestamp indicating when the invoice was paid"
  }

  dimension_group: money_received {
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
    sql: ${TABLE}.money_received_at ;;
    description: "Timestamp indicating when the money was received"
  }

  dimension_group: issued {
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
    sql: ${TABLE}.issued_at ;;
    description: "Timestamp indicating when the invoice was issued"
  }

  dimension: ns_journal_entry_id_array {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.ns_journal_entry_id_array ;;
    description: "Array of journal entry IDs associated with the invoice in Netsuite"
  }

  dimension: ns_reconciliation_id_array {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.ns_reconciliation_id_array ;;
    description: "Array of reconciliation IDs related to the invoice in Netsuite"
  }

  dimension: ns_transaction_id_array {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.ns_transaction_id_array ;;
    description: "Array of transaction IDs from Netsuite linked to the invoice"
  }

#}

}
