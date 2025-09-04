view: reconciliation_payslips_payout {
  sql_table_name:
   -- if dev -- dev_analytics.accounting.reconciliation_payslips_payout
   -- if prod -- analytics.accounting.reconciliation_payslips_payout
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:09/04/25;;
## Updated date:09/04/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: surrogate_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.surrogate_key ;;
    description: ""
  }

  dimension: report_type {
    type: string
    sql: ${TABLE}.report_type ;;
    description: "defines whether the record derives from the monthly snapshot or the hourly built intermediate data model"
  }

  dimension: payslip_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.payslip_id ;;
    description: "Identifier of the payslip associated with the payout"
  }

  dimension: payout_package_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.payout_package_id ;;
    description: "Identifier of the payout package grouped under the payout"
  }

  dimension: reconciliation_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.reconciliation_id ;;
    description: "Identifier of the treasury reconciliation linked to the payout"
  }

  dimension: ns_journal_entry_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.ns_journal_entry_id ;;
    description: "NetSuite journal entry identifier recorded for the payout"
  }

  dimension: source {
    type: string
    sql: ${TABLE}.source ;;
    description: "Origin of the record indicating whether it comes from payslip match, reconciliation match or liabilities aggregation"
  }

  dimension: payslip_match_case_description {
    type: string
    sql: ${TABLE}.payslip_match_case_description ;;
    description: "Match category inherited from the finance payslip model describing the original payslip reconciliation outcome"
  }

  dimension: tms_deel_platform_type {
    type: string
    sql: ${TABLE}.tms_deel_platform_type ;;
    description: "Platform type assigned to the reconciliation in the treasury system"
  }

  dimension: match_case_description {
    type: string
    sql: ${TABLE}.match_case_description ;;
    description: "Categorization describing the reconciliation outcome between platform records and NetSuite"
  }

  dimension: amount_usd {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.amount_usd ;;
    description: "Platform payout amount expressed in USD after business logic selection"
  }

  dimension: amount_lc {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.amount_lc ;;
    description: "Platform payout amount expressed in local currency after business logic selection"
  }

  dimension: ns_amount_usd {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.ns_amount_usd ;;
    description: "NetSuite amount for the payout expressed in USD"
  }

  dimension: ns_amount_lc {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.ns_amount_lc ;;
    description: "NetSuite amount for the payout expressed in local currency"
  }

  dimension: diff_lc {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.diff_lc ;;
    description: "Absolute difference between platform and NetSuite amounts in local currency after reconciliation logic"
  }

  dimension: diff_usd {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.diff_usd ;;
    description: "Absolute difference between platform and NetSuite amounts in USD after reconciliation logic"
  }

  dimension: is_tms_reconciled {
    type: yesno
    group_label: " Booelans"
    sql: ${TABLE}.is_tms_reconciled ;;
    description: "Indicates if the payout is reconciled in the treasury system"
  }

  dimension: is_amount_consistent {
    type: yesno
    group_label: " Booelans"
    sql: ${TABLE}.is_amount_consistent ;;
    description: "Indicates if amounts match within the defined tolerance for reconciliation"
  }

  dimension: is_ns_automated_creation {
    type: yesno
    group_label: " Booelans"
    sql: ${TABLE}.is_ns_automated_creation ;;
    description: "Indicates if the NetSuite entry is created by an automated process"
  }

  dimension: is_duplicate_payslip {
    type: yesno
    group_label: " Booelans"
    sql: ${TABLE}.is_duplicate_payslip ;;
    description: "Flags if the payslip is detected as a duplicate"
  }

  dimension: is_payroll_test {
    type: yesno
    group_label: " Booelans"
    sql: ${TABLE}.is_payroll_test ;;
    description: "Flags if the payslip is marked as a payroll test"
  }

  dimension: is_payslip_with_payroll_test {
    type: yesno
    group_label: " Booelans"
    sql: ${TABLE}.is_payslip_with_payroll_test ;;
    description: "Flags if the payslip is linked to any payroll test scenario"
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
    description: "NetSuite transaction date associated with the payout"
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
    description: "NetSuite posting date associated with the payout"
  }

  dimension_group: payslip_published {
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
    sql: ${TABLE}.payslip_published_at ;;
    description: "Timestamp when the payslip is published in the platform"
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
    sql: ${TABLE}.tms_transaction_created_date ;;
    description: "Timestamp when the treasury transaction is created"
  }

  dimension: ns_journal_entry_id_array {
    type: string
    group_label: " IDs arrays"
    sql: ${TABLE}.ns_journal_entry_id_array ;;
    description: "List of NetSuite journal entry identifiers tied to the record"
  }

  dimension: ns_external_id_prefix_array {
    type: string
    group_label: " IDs arrays"
    sql: ${TABLE}.ns_external_id_prefix_array ;;
    description: "List of NetSuite external ID prefixes associated with the entries"
  }

  dimension: ns_external_id_suffix_array {
    type: string
    group_label: " IDs arrays"
    sql: ${TABLE}.ns_external_id_suffix_array ;;
    description: "List of NetSuite external ID suffixes associated with the entries"
  }

  dimension: ns_reconciliation_id_array {
    type: string
    group_label: " IDs arrays"
    sql: ${TABLE}.ns_reconciliation_id_array ;;
    description: "List of NetSuite reconciliation identifiers related to the entries"
  }

  dimension: ns_transaction_id_array {
    type: string
    group_label: " IDs arrays"
    sql: ${TABLE}.ns_transaction_id_array ;;
    description: "List of NetSuite transaction identifiers associated with the record"
  }

  dimension: ns_payslip_id_array {
    type: string
    group_label: " IDs arrays"
    sql: ${TABLE}.ns_payslip_id_array ;;
    description: "List of payslip identifiers captured from NetSuite entries"
  }

  dimension: ns_created_by_email_array {
    type: string
    group_label: " IDs arrays"
    sql: ${TABLE}.ns_created_by_email_array ;;
    description: "List of creator emails recorded on the NetSuite entries"
  }

  dimension: ns_posting_date_array {
    type: string
    group_label: " IDs arrays"
    sql: ${TABLE}.ns_posting_date_array ;;
    description: "List of NetSuite posting dates from the related entries"
  }

  dimension: ns_account_number_array {
    type: string
    group_label: " IDs arrays"
    sql: ${TABLE}.ns_account_number_array ;;
    description: "List of NetSuite account numbers used on the payout entries"
  }

  dimension: tms_direction_array {
    type: string
    group_label: " IDs arrays"
    sql: ${TABLE}.tms_direction_array ;;
    description: "List of distinct transaction directions from the treasury system for the reconciliation"
  }

  dimension: tms_reconciliation_tag_array {
    type: string
    group_label: " IDs arrays"
    sql: ${TABLE}.tms_reconciliation_tag_array ;;
    description: "List of tags assigned to the reconciliation in the treasury system"
  }

  dimension: dbt_scd_id {
    type: string
    sql: ${TABLE}.dbt_scd_id ;;
    description: "A unique key generated for each snapshotted record."
  }

  dimension_group: dbt_updated {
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
    sql: ${TABLE}.dbt_updated_at ;;
    description: "The timestamp of the source record when this snapshot row was inserted."
  }

  dimension_group: dbt_valid_from {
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
    sql: ${TABLE}.dbt_valid_from ;;
    description: "The timestamp when this snapshot row was first inserted."
  }

  dimension_group: dbt_valid_to {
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
    sql: ${TABLE}.dbt_valid_to ;;
    description: "The timestamp when this row became invalidated."
  }

#}

}
