view: reconciliation_contractor_withdrawals {
  sql_table_name:
   -- if dev -- dev_analytics.accounting.reconciliation_contractor_withdrawals
   -- if prod -- analytics.accounting.reconciliation_contractor_withdrawals
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:01/23/25;;
## Updated date:01/23/25;;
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
    description: "Unique key generated from transaction_id, tms_reconciliation_id, ns_repayment_id, journal_entry_id, tms_transaction_date"
  }

  dimension: transaction_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.transaction_id ;;
    description: "Platform Transaction ID"
  }

  dimension: profile_id {
    type: string
    group_label: " IDs"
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

  dimension: tms_reconciliation_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.tms_reconciliation_id ;;
    description: "Treasury financial transaction reconciliation -id"
  }

  dimension: failed_payout_financial_transaction_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.failed_payout_financial_transaction_id ;;
    description: "Financial transaction id for failed payout"
  }

  dimension: ns_journal_entry_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.ns_journal_entry_id ;;
    description: "NetSuite journal entry id"
  }

  dimension: ns_list_transaction_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.ns_list_transaction_id ;;
    description: "NetSuite list transaction id"
  }

  dimension: ns_external_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.ns_external_id ;;
    description: "NetSuite external id"
  }

  dimension: ns_transaction_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.ns_transaction_id ;;
    description: "NetSuite transaction id"
  }

  dimension: ns_profile_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.ns_profile_id ;;
    description: "Profile_id from netsuite"
  }

  dimension: ns_repayment_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.ns_repayment_id ;;
    description: "Repaymenet id from netsuite"
  }

  dimension: ns_payout_fee_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.ns_payout_fee_id ;;
    description: "Payout fee id from netsuite"
  }

  dimension: ns_advance_repayment_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.ns_advance_repayment_id ;;
    description: "Advance repayment id from netsuite"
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

  dimension: source {
    type: string
    sql: ${TABLE}.source ;;
    description: "Describes from which logic the records comes from. One off: payout_client_refund or payout_withdrawals."
  }

  dimension: match_case_description {
    type: string
    sql: ${TABLE}.match_case_description ;;
    description: "Describes the matching case between platform data and NetSuite data based on date and amount comparisons"
  }

  dimension: amount_lc {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.amount_lc ;;
    description: "Transaction amount in LKC"
  }

  dimension: amount_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.amount_usd ;;
    description: "Transaction amount in USD"
  }

  dimension: ns_amount_lc {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.ns_amount_lc ;;
    description: "NS journal entry amount in LC"
  }

  dimension: ns_amount_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.ns_amount_usd ;;
    description: "NS journal entry amount in USD"
  }

  dimension: diff_lc {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.diff_lc ;;
    description: "Difference between NS and platform amount, in local currency"
  }

  dimension: diff_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.diff_usd ;;
    description: "Difference between NS and platform amount, in USD"
  }

  dimension: has_same_profile_id {
    type: yesno
    group_label: " Boolean"
    sql: ${TABLE}.has_same_profile_id ;;
    description: "Flag if NS and platform profile_id are the same"
  }

  dimension: ns_is_ns_automated_creation {
    type: yesno
    group_label: " Boolean"
    sql: ${TABLE}.ns_is_ns_automated_creation ;;
    description: "Boolean indicating if the transaction was automatically uploaded on netsuite"
  }

  dimension: is_amount_consistent {
    type: yesno
    group_label: " Boolean"
    sql: ${TABLE}.is_amount_consistent ;;
    description: "boolean to check if amount is consistent.
It can compare amounts for: margin models, deel cards (TMS amount), and deel advance."
  }

  dimension: is_contractor_blocked {
    type: yesno
    sql: ${TABLE}.is_contractor_blocked ;;
    description: "Indicates if the contractor is blocked on platform"
  }

  dimension: is_tms_reconciled {
    type: yesno
    group_label: " Boolean"
    sql: ${TABLE}.is_tms_reconciled ;;
    description: "Flags if withdrawal is reconciled with tms transaction"
  }

  dimension: is_date_match {
    type: yesno
    group_label: " Boolean"
    sql: ${TABLE}.is_date_match ;;
    description: "Compares if NS and platform date match"
  }

  dimension: is_withdrawal_with_many_reconciliations {
    type: yesno
    group_label: " Boolean"
    sql: ${TABLE}.is_withdrawal_with_many_reconciliations ;;
    description: "Indicates if a given withdrawal has more than 1 reconciliation"
  }

  dimension_group: paid_at {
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
    description: "withdrawal paid at date"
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

  dimension_group: ns_transaction_at {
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
    description: "netsuite posting date"
  }

  dimension_group: tms_transaction_at {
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
    description: "Date of withdrawal, as per TMS"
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
