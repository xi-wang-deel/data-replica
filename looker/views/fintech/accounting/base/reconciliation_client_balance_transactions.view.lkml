view: reconciliation_client_balance_transactions {
  sql_table_name:
   -- if dev -- dev_analytics.accounting.reconciliation_client_balance_transactions
   -- if prod -- analytics.accounting.reconciliation_client_balance_transactions
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:08/04/25;;
## Updated date:08/04/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: surrogate_key {
    type: string
    group_label: " IDs"
    primary_key: yes
    sql: ${TABLE}.surrogate_key ;;
    description: ""
  }

  dimension: report_type {
    type: string
    sql: ${TABLE}.report_type ;;
    description: "defines whether the record derives from the monthly snapshot or the hourly built intermediate data model"
  }

  dimension: item_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.item_id ;;
    description: "Identifier of the client balance transaction item in the Deel platform ledger"
  }

  dimension: ns_invoice_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.ns_invoice_id ;;
    description: "Identifier of the related invoice recorded in Netsuite"
  }

  dimension: ns_client_balance_transaction_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.ns_client_balance_transaction_id ;;
    description: "Identifier of the client balance transaction in Netsuite derived from the external ID suffix"
  }

  dimension: ns_reconciliation_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.ns_reconciliation_id ;;
    description: "Identifier of the reconciliation record in Netsuite"
  }

  dimension: ns_journal_entry_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.ns_journal_entry_id ;;
    description: "Identifier of the journal entry in Netsuite associated with the transaction"
  }

  dimension: ns_transaction_id {
    group_label: " IDs"
    sql: ${TABLE}.ns_transaction_id ;;
    description: "Identifier of the raw transaction record in Netsuite"
  }

  dimension: transaction_type {
    type: string
    sql: ${TABLE}.transaction_type ;;
    description: "Indicates whether the transaction is a credit or debit based on the amount sign"
  }

  dimension: join_type {
    type: string
    sql: ${TABLE}.join_type ;;
    description: "Indicates which identifier was used to join platform and Netsuite records (invoice_id, client_balance_transaction_id, reconciliation_id)"
  }

  dimension: source {
    type: string
    sql: ${TABLE}.source ;;
    description: "Shows whether the record exists in both systems, only on the platform, or only in Netsuite"
  }

  dimension: client_balance_type {
    type: string
    sql: ${TABLE}.client_balance_type ;;
    description: "Type from client_balance_transaction_reconciliation"
  }

  dimension: ns_external_id_prefix {
    type: string
    sql: ${TABLE}.ns_external_id_prefix ;;
    description: "Prefix of the Netsuite external ID specifying the transaction nature or source"
  }

  dimension: match_case_subtype {
    type: string
    sql: ${TABLE}.match_case_subtype ;;
    description: "Detailed reconciliation classification describing the specific match status or issue"
  }

  dimension: match_case_type {
    type: string
    sql: ${TABLE}.match_case_type ;;
    description: "High-level category of the reconciliation result"
  }

  dimension: amount_usd {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.amount_usd ;;
    description: "Amount of the transaction in USD recorded on the Deel platform"
  }

  dimension: amount_lc {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.amount_lc ;;
    description: "Amount of the transaction in local currency recorded on the Deel platform"
  }

  dimension: ns_amount_usd {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.ns_amount_usd ;;
    description: "Amount in USD recorded in Netsuite"
  }

  dimension: ns_amount_lc {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.ns_amount_lc ;;
    description: "Amount in local currency recorded in Netsuite"
  }

  dimension: diff_lc {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.diff_lc ;;
    description: "difference between platform and Netsuite local currency amounts"
  }

  dimension: diff_usd {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.diff_usd ;;
    description: "difference between platform and Netsuite USD amounts"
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
    description: "Date when the transaction occurred in Netsuite"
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
    description: "Date when the transaction was posted in Netsuite"
  }

  dimension_group: created {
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
    description: "Timestamp when the client balance transaction was created on the platform"
  }

  dimension_group: available {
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
    sql: ${TABLE}.available_at ;;
    description: "Timestamp when the transaction amount became available on the platform"
  }

  dimension: client_balance_transaction_id_array {
    type: string
    group_label: " IDs"
    sql: array_to_string(${TABLE}.client_balance_transaction_id_array, ', ') ;;
    description: "Array listing all related client_balance_transaction_id"
  }

  dimension: ns_journal_entry_id_array {
    type: string
    group_label: " IDs"
    sql: array_to_string(${TABLE}.ns_journal_entry_id_array, ', ') ;;
    description: "Array listing all related Netsuite journal entry IDs"
  }

  dimension: ns_reconciliation_id_array {
    type: string
    group_label: " IDs"
    sql: array_to_string(${TABLE}.ns_reconciliation_id_array, ', ') ;;
    description: "Array listing all related Netsuite reconciliation IDs"
  }

  dimension: ns_transaction_id_array {
    type: string
    group_label: " IDs"
    sql: array_to_string(${TABLE}.ns_transaction_id_array, ', ') ;;
    description: "Array listing all related Netsuite transaction IDs"
  }

  dimension: ns_journal_entry_id_paired_array {
    type: string
    group_label: " IDs"
    sql: array_to_string(${TABLE}.ns_journal_entry_id_paired_array, ', ') ;;
    description: "Array listing all Netsuite journal entries from the paired balance transaction"
  }

  dimension: ns_posting_date_array {
    type: string
    group_label: " IDs"
    sql: array_to_string(${TABLE}.ns_posting_date_array, ', ') ;;
    description: "Array listing all related Netsuite posting date"
  }

  dimension: ns_created_by_email_array {
    type: string
    group_label: " IDs"
    sql: array_to_string(${TABLE}.ns_created_by_email_array, ', ') ;;
    description: "Array listing NS created_by_email"
  }

  dimension: ns_memo_array {
    type: string
    sql: array_to_string(${TABLE}.ns_memo_array, ', ') ;;
    description: "Array listing all related Netsuite transaction memos"
  }

  dimension: organization_id_array {
    type: string
    group_label: " IDs"
    sql: array_to_string(${TABLE}.organization_id_array, ', ') ;;
    description: "Array listing all related organization IDs"
  }

  dimension: tms_receiver_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.tms_receiver_id ;;
    description: "TMS receiver ID from treasury reconciliations"
  }

  dimension: tms_sender_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.tms_sender_id ;;
    description: "TMS sender ID from treasury reconciliations"
  }

  dimension: tms_explanation {
    type: string
    sql: ${TABLE}.tms_explanation ;;
    description: "TMS explanation from treasury reconciliations"
  }

  dimension: tms_financial_transaction_id_array {
    type: string
    group_label: " IDs"
    sql: array_to_string(${TABLE}.tms_financial_transaction_id_array, ', ') ;;
    description: "Array listing all related TMS financial transaction IDs"
  }

  dimension: dbt_scd_id {
    type: string
    hidden: yes
    sql: ${TABLE}.dbt_scd_id ;;
    description: "A unique key generated for each snapshotted record."
  }

  dimension_group: dbt_updated {
    type: time
    hidden: yes
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.dbt_updated_at ;;
    description: "The timestamp of the source record when this snapshot row was inserted."
  }

  dimension_group: dbt_valid_from {
    type: time
    hidden: yes
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.dbt_valid_from ;;
    description: "The timestamp when this snapshot row was first inserted."
  }

  dimension_group: dbt_valid_to {
    type: time
    hidden: yes
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.dbt_valid_to ;;
    description: "The timestamp when this row became invalidated."
  }

#}

}
