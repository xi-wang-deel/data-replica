view: reconciliation_contractor_payins {
  sql_table_name:
   -- if dev -- dev_analytics.accounting.reconciliation_contractor_payins
   -- if prod -- analytics.accounting.reconciliation_contractor_payins
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:02/18/25;;
## Updated date:02/18/25;;
## Description: This table reconciles contractor payins data with NetSuite transaction lines, providing transaction details, currency,
##  and amount comparisons to identify discrepancies and ensure data consistency.;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Unique key generated from transaction_id, invoice_id, ns_journal_entry_id, paid_date, ns_transaction_date."
  }

  dimension: transaction_id {
    type: string
    sql: ${TABLE}.transaction_id ;;
    description: "Platform Transaction ID"
  }

  dimension: tms_reconciliation_id {
    type: string
    sql: ${TABLE}.tms_reconciliation_id ;;
    description: "TMS Reconciliation ID"
  }

  dimension: ns_invoice_id {
    type: string
    sql: ${TABLE}.ns_invoice_id ;;
    description: "Netsuite invoice ID"
  }

  dimension: return_financial_transaction_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.return_financial_transaction_id ;;
    description: "Financial transaction id for returned payin"
  }

  dimension: profile_id {
    type: string
    sql: ${TABLE}.profile_id ;;
    description: "Contractor profile ID"
  }

  dimension: contract_id {
    type: string
    sql: ${TABLE}.contract_id ;;
    description: "ID of the contract"
  }

  dimension: ns_account_number {
    type: string
    sql: ${TABLE}.ns_account_number ;;
    description: "NetSuite account number"
  }

  dimension: ns_created_by_email {
    type: string
    sql: ${TABLE}.ns_created_by_email ;;
    description: "NS employee email"
  }

  dimension: invoice_id {
    type: string
    sql: ${TABLE}.invoice_id ;;
    description: "Platform Invoice ID"
  }

  dimension: ns_journal_entry_id {
    type: string
    sql: ${TABLE}.ns_journal_entry_id ;;
    description: "NetSuite journal entry id"
  }

  dimension: ns_profile_id {
    type: string
    sql: ${TABLE}.ns_profile_id ;;
    description: "Profile_id from netsuite"
  }

  dimension: source {
    type: string
    sql: ${TABLE}.source ;;
    description: "Describes from which type of reconciliation this records is coming from."
  }

  dimension: transaction_currency {
    type: string
    sql: ${TABLE}.transaction_currency ;;
    description: "Currency of the transaction"
  }

  dimension: contract_contractor_type {
    type: string
    sql: ${TABLE}.contract_contractor_type ;;
    description: "Contract contractor type"
  }

  dimension: ns_currency {
    type: string
    sql: ${TABLE}.ns_currency ;;
    description: "Currency of the transaction in Netsuite"
  }

  dimension: match_case_description {
    type: string
    sql: ${TABLE}.match_case_description ;;
    description: "Describes the matching case between platform data and NetSuite data based on date and amount comparisons"
  }

  dimension: ns_transaction_id {
    type: string
    sql: ${TABLE}.ns_transaction_id ;;
    description: "Netsuite transaction id"
  }

    dimension: ns_transaction_line_id {
    type: string
    sql: ${TABLE}.ns_transaction_line_id ;;
    description: "Netsuite transaction line id"
  }

    dimension: ns_external_id {
    type: string
    sql: ${TABLE}.ns_external_id ;;
    description: "Netsuite external id"
  }

    dimension: ns_list_transaction_id {
    type: string
    sql: ${TABLE}.ns_list_transaction_id ;;
    description: "List of netsuite transaction id"
  }

    dimension: ns_advance_id {
    type: string
    sql: ${TABLE}.ns_advance_id ;;
    description: "Netsuite advance id"
  }

    dimension: ns_invoice_paid_to_contractor_id {
    type: string
    sql: ${TABLE}.ns_invoice_paid_to_contractor_id ;;
    description: "Transaction id for types invoice_paid_to_contractor for microserve"
  }

  dimension: amount_lc {
    type: number
    sql: ${TABLE}.amount_lc ;;
    description: "Transaction amount in LC"
  }

  dimension: amount_usd {
    type: number
    sql: ${TABLE}.amount_usd ;;
    description: "Transaction amount in USD"
  }

  dimension: ns_amount_lc {
    type: number
    sql: ${TABLE}.ns_amount_lc ;;
    description: "NS journal entry amount in LC"
  }

  dimension: ns_amount_usd {
    type: number
    sql: ${TABLE}.ns_amount_usd ;;
    description: "NS journal entry amount in USD"
  }

  dimension: diff_lc {
    type: string
    sql: ${TABLE}.diff_lc ;;
    description: "Difference between NS and platform amount, in local currency"
  }

  dimension: diff_usd {
    type: string
    sql: ${TABLE}.diff_usd ;;
    description: "Difference between NS and platform amount, in USD"
  }

  dimension: has_same_profile_id {
    type: yesno
    sql: ${TABLE}.has_same_profile_id ;;
    description: "Flag if NS and platform profile_id are the same"
  }

  dimension: is_contractor_blocked {
    type: yesno
    sql: ${TABLE}.is_contractor_blocked ;;
    description: "Indicates if the contractor is blocked on platform"
  }

  dimension: is_amount_consistent {
    type: yesno
    sql: ${TABLE}.is_amount_consistent ;;
    description: "boolean to check if amount is consistent."
  }

  dimension: is_date_match {
    type: yesno
    sql: ${TABLE}.is_date_match ;;
    description: "Boolean indicating if both ns and platform date are matching."
  }

  dimension: is_tms_reconciled {
    type: yesno
    sql: ${TABLE}.is_tms_reconciled ;;
    description: "Boolean indicating if the transaction is reconciled on tms."
  }

  dimension: ns_is_ns_automated_creation {
    type: yesno
    group_label: " Boolean"
    sql: ${TABLE}.ns_is_ns_automated_creation ;;
    description: "Boolean indicating if the transaction was automatically uploaded on netsuite"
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
    description: "netsuite transaction date"
  }

  dimension_group: platform {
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
    sql: ${TABLE}.platform_date ;;
    description: "Platform date"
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
    description: "Payins paid at"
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
    description: "Invoice paid at"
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
    sql: ${TABLE}.tms_transaction_date ;;
    description: "Invoice paid at"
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
    description: "Netsuite posting date"
  }

  dimension_group: ns_reversal {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.ns_reversal_date ;;
    description: "Date of the reversal, only for fx reevaluation"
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
