view: reconciliation_revenue_parent_invoices {
  sql_table_name:
   -- if dev -- dev_analytics.accounting.reconciliation_revenue_parent_invoices
   -- if prod -- analytics.accounting.reconciliation_revenue_parent_invoices
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:03/20/25;;
## Updated date:03/20/25;;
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
    description: "Unique key generated from reconciliation_id, invoice_id, ns_account_number, ns_journal_entry_id, fintech_invoice_payment_status"
  }

  dimension: reconciliation_id {
    type: string
    group_label: " IDs"
    sql: round(${TABLE}.reconciliation_id, 0) ;;
    description: "Unique identifier for each reconciliation entry"
  }

  dimension: ns_journal_entry_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.ns_journal_entry_id ;;
    description: "Journal entry ID from Netsuite"
  }

  dimension: ns_account_number {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.ns_account_number ;;
    description: "Account number from Netsuite"
  }

  dimension: source {
    type: string
    sql: ${TABLE}.source ;;
    description: "Indicates whether the entry originates from pay-in, Netsuite, or both"
  }

  dimension: external_id_prefix {
    type: string
    sql: ${TABLE}.external_id_prefix ;;
    description: "External id prefix - string before the ':'"
  }

  dimension: match_case_description {
    type: string
    sql: ${TABLE}.match_case_description ;;
    description: "Describes the reconciliation case based on amount consistency and match conditions"
  }

  dimension: ns_account_name {
    type: string
    sql: ${TABLE}.ns_account_name ;;
    description: "Name of the Netsuite account"
  }

  dimension: ns_account_description {
    type: string
    sql: ${TABLE}.ns_account_description ;;
    description: "Description of the Netsuite account"
  }

  dimension: fintech_invoice_payment_status {
    type: string
    sql: ${TABLE}.fintech_invoice_payment_status ;;
    description: "Status of the fintech invoice payment related to the reconciliation"
  }

  dimension: client_payment_invoice_type {
    type: string
    sql: ${TABLE}.client_payment_invoice_type ;;
    description: "Type of client payment"
  }

  dimension: payin_rev_stream {
    type: string
    sql: ${TABLE}.payin_rev_stream ;;
    description: "Revenue stream classification"
  }

  dimension: payin_rev_amount_lc {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.payin_rev_amount_lc ;;
    description: "Local currency amount for the pay-in revenue stream"
  }

  dimension: ns_lc_amount {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.ns_lc_amount ;;
    description: "Local currency amount recorded in Netsuite"
  }

  dimension: diff_lc {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.diff_lc ;;
    description: "Difference in local currency between pay-in revenue and Netsuite records"
  }

  dimension: payin_rev_amount_usd {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.payin_rev_amount_usd ;;
    description: "USD amount for the pay-in revenue stream"
  }

  dimension: ns_usd_amount {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.ns_usd_amount ;;
    description: "USD amount recorded in Netsuite"
  }

  dimension: diff_usd {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.diff_usd ;;
    description: "Difference in USD between pay-in revenue and Netsuite records"
  }

  dimension: fintech_revenue_usd {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.fintech_revenue_usd ;;
    description: "Total fintech revenue in USD"
  }

  dimension: reconciliation_exists_in_tms {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.reconciliation_exists_in_tms ;;
    description: "Indicates if the reconciliation entry exists in the TMS system"
  }

  dimension: is_amount_consistent_usd {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_amount_consistent_usd ;;
    description: "Boolean flag indicating if the amount in USD matches exactly"
  }

  dimension: is_amount_close_match_usd {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_amount_close_match_usd ;;
    description: "Boolean flag indicating if the amount in USD is a close match"
  }

  dimension: is_amount_consistent_lc {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_amount_consistent_lc ;;
    description: "Boolean flag indicating if the amount in LC matches exactly"
  }

  dimension: is_amount_close_match_lc {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_amount_close_match_lc ;;
    description: "Boolean flag indicating if the amount in LC is a close match"
  }

  dimension_group: invoice_paid {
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
    sql: ${TABLE}.invoice_paid_at ;;
    description: "Timestamp indicating when the invoice was paid"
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
    description: "Transaction date recorded in Netsuite"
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
    description: "Posting period recorded in Netsuite"
  }

  dimension_group: tms_transaction_created {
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
    sql: ${TABLE}.tms_transaction_created_at ;;
    description: ""
  }

  dimension: invoice_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.invoice_id ;;
    description: "invoice_id"
  }

  dimension: invoice_id_array {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.invoice_id_array ;;
    description: "Array of invoices"
  }

  dimension: reconciliation_id_array {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.reconciliation_id_array ;;
    description: "Array of reconciliation_id"
  }

  dimension: invoice_status {
    type: string
    sql: ${TABLE}.invoice_status ;;
    description: "Status of the invoices"
  }

  dimension_group: dbt_valid_from {
    type: time
    timeframes: [
      raw,
      time,
      date
    ]
    sql: ${TABLE}.dbt_valid_from ;;
    group_label: "Snapshot Timestamps"
    description: "First date from which this record is valid from in the snapshots"
 }

  dimension_group: dbt_valid_to {
    type: time
    timeframes: [
      raw,
      time,
      date
    ]
    sql: ${TABLE}.dbt_valid_to ;;
    group_label: "Snapshot Timestamps"
    description: "First date from which this record is valid until in the snapshots. If null, still valid"
  }

  dimension_group: dbt_updated {
    type: time
    timeframes: [
      raw,
      time,
      date
    ]
    sql: ${TABLE}.dbt_updated_at ;;
    group_label: "Snapshot Timestamps"
    description: "Time at which the record was updated in the snapshots"
  }

  dimension: report_type {
    type: string
    sql: ${TABLE}.report_type ;;
    group_label: "Snapshot"
    description: "Indicates if the data is coming from snapshot or live."
  }
#}

}
