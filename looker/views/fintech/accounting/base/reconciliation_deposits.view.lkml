view: deposit_reconciliations {
  sql_table_name:
   -- if dev -- dev_analytics.accounting.reconciliation_deposits
   -- if prod -- analytics.accounting.reconciliation_deposits
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:10/25/24;;
## Updated date:10/25/24;;
## Description:None;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    group_label: " IDs"
    sql: ${TABLE}.unique_key ;;
    description: "Unique key generated from invoice_id, ns_journal_entry_id, and contract_id"
  }

  dimension: invoice_id {
    type: string
    group_label: " IDs"
    sql: round(${TABLE}.invoice_id,0) ;;
    description: "Id of the invoice"
    link: {
      label: "View Invoice in Admin"
      url: "https://admin.deel.network/invoices/single/{{ value | round }}"
    }
  }

  dimension: ns_invoice_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.invoice_id ;;
    description: "Id of the invoice"
    link: {
      label: "View Invoice in Admin"
      url: "https://admin.deel.network/invoices/single/{{ value | round }}"
    }
  }

  dimension: ns_journal_entry_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.ns_journal_entry_id ;;
    description: "Journal Entry ID from NetSuite transaction lines"
  }

  dimension: contract_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.contract_id ;;
    description: "References publiccontractid"
  }

  dimension: invoice_id_array {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.invoice_id_array ;;
    description: "Array of invoice_id (child_invoice or credit note)"
  }

  dimension: ns_tms_reconciliation_id_array {
    type: string
    group_label: " IDs"
    sql:
      array_to_string(${TABLE}.ns_reconciliation_id_array, ',') ;;
    description: "Array of reconciliation_ids in NS JE "
  }

  dimension: organization_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.organization_id ;;
    description: "Identifier for the organization responsible for the invoice"
  }

  dimension: recipient_legal_entity_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.recipient_legal_entity_id ;;
    description: "ID of the legal entity that received the deposit or refund"
  }

  dimension: ns_transaction_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.contract_id ;;
    description: "NS transaction_id"
  }

  dimension: ns_account_number {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.ns_account_number ;;
    description: "Account number from NetSuite transaction lines"
  }

  dimension: source {
    type: string
    sql: ${TABLE}.source ;;
    description: "Indicates the data source: 'both' for matching deposit and NetSuite, 'deposit' for deposit only, 'netsuite' for NetSuite only"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "Invoice type"
  }

  dimension: transaction_type {
    type: string
    sql: ${TABLE}.transaction_type ;;
    description: "Deposit or refund"
  }

  dimension: invoice_status {
    type: string
    sql: ${TABLE}.invoice_status ;;
    description: "Status of the invoice"
  }

  dimension: deposit_data_source {
    type: string
    sql: ${TABLE}.deposit_data_source ;;
    description: "Source from which the transaction was derived (e.g. hourly_report, credit_note)"
  }

  dimension: deposit_data_description {
    type: string
    sql: ${TABLE}.deposit_data_description ;;
    description: "Explains the logic applied to capture deposit/refund event"
  }

  dimension: refund_source_deposit_status {
    type: string
    sql: ${TABLE}.refund_source_deposit_status ;;
    description: "Status of the refund_for_invoice_id"
  }

  dimension: deposit_currency {
    type: string
    sql: ${TABLE}.deposit_currency ;;
    description: "Payment currency of the contract, derived based on Shield refunds or the invoice currency"
  }

  dimension: payment_currency {
    type: string
    sql: ${TABLE}.payment_currency ;;
    description: "Payment currency of the contract, derived based on Shield refunds or the invoice currency"
  }

  dimension: ns_currency {
    type: string
    sql: ${TABLE}.ns_currency ;;
    description: "Currency from NetSuite transaction lines"
  }

  dimension: ns_created_by_email {
    type: string
    sql: ${TABLE}.ns_created_by_email ;;
    description: "NS employee email that created the transaction"
  }

  dimension: lc_amount {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.lc_amount ;;
    description: "Local currency amount from the deposit"
  }

  dimension: usd_amount {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.usd_amount ;;
    description: "USD amount of the deposit, calculated using NetSuite amounts when available"
  }

  dimension: ns_lc_amount {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.ns_lc_amount ;;
    description: "Local currency amount from NetSuite transaction lines"
  }

  dimension: ns_usd_amount {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.ns_usd_amount ;;
    description: "USD amount from NetSuite transaction lines"
  }

  dimension: diff_lc {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.diff_lc ;;
    description: "Difference between deposit lc_amount and ns_lc_amount"
  }

  dimension: diff_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.diff_usd ;;
    description: "Difference between deposit usd_amount and ns_usd_amount"
  }

  dimension: rn_invoice_filter {
    type: number
    value_format_name: decimal_0
    sql: ${TABLE}.rn_invoice_filter ;;
    description: "Sometimes the same refund appears in multiple JEs, which makes the sum of deposit_liabilities incorrect. This field will be used to calculate the correct total for deposit_liabilities"
  }

  dimension: contract_deposit_balance_lc {
    type: number
    value_format_name: decimal_0
    sql: ${TABLE}.contract_deposit_balance_lc ;;
    description: "Current contract balance in LC, used as a filter to identify negative balance contracts"
  }

  dimension: contract_deposit_balance_usd {
    type: number
    value_format_name: decimal_0
    sql: ${TABLE}.contract_deposit_balance_usd ;;
    description: "Current contract balance in usd, used as a filter to identify negative balance contracts"
  }

  dimension: ci_cn_fx_diff_usd {
    type: number
    value_format_name: decimal_0
    sql: ${TABLE}.ci_cn_fx_diff_usd ;;
    description: "Difference between deposit amount and refund amount in USD, when LC = 0"
  }

  dimension: close_match {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.close_match ;;
    description: "Indicates whether the local currency amounts (lc_amount and ns_lc_amount) are within 5 lc of each other"
  }

  dimension: is_deposit_date_match {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_deposit_date_match ;;
    description: "Indicates whether transacted_date matches ns_transaction_date"
  }

  dimension: is_deposit_year_month_match {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_deposit_year_month_match ;;
    description: "Indicates whether transacted_date and ns_transaction_date are in the same month and year"
  }

  dimension: is_lc_amount_approximate_match {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_lc_amount_approximate_match ;;
    description: "Indicates whether the difference between lc_amount and ns_lc_amount is less than or equal to 1"
  }

  dimension: is_usd_amount_approximate_match {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_usd_amount_approximate_match ;;
    description: "Indicates whether the difference between usd_amount and ns_usd_amount is less than or equal to 5"
  }

  dimension: is_currency_match {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_currency_match ;;
    description: "Indicates whether deposit_currency matches ns_currency"
  }

  dimension: is_dup_invoice {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_dup_invoice ;;
    description: "Indicates whether an invoice has duplicates by checking if the total count of records within the same invoice_id"
  }

  dimension: is_dup_ns_je {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_dup_ns_je ;;
    description: "Indicates whether an NS JE has duplicates by checking if the total count of records within the same NS JE"
  }

  dimension: match_case_description {
    type: string
    sql: ${TABLE}.match_case_description;;
    description: "Describes the matching case between deposit data and NetSuite data based on date and amount comparisons"
  }

  dimension_group: transacted {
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
    sql: ${TABLE}.transacted_date ;;
    description: "Date which is derived from money_received_at"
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
    description: "Transaction date from NetSuite"
  }

  dimension_group: ns_reversal {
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
    sql: ${TABLE}.ns_reversal_date ;;
    description: "Reversal date from NetSuite"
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
    description: "Money received at from the invoice"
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
    description: "Posting date from NetSuite"
  }

  dimension_group: ns_transaction_created_by {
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
    sql: ${TABLE}.ns_transaction_created_at ;;
    description: "Date when the NS JE was created"
  }

  dimension_group: invoice_updated {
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
    sql: ${TABLE}.invoice_updated_at ;;
    description: "Invoice updated at"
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
