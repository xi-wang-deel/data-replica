view: reconciliation_contractor_withdrawal_clearing {
  sql_table_name:
   -- if dev -- dev_analytics.accounting.reconciliation_contractor_withdrawal_clearing
   -- if prod -- analytics.accounting.reconciliation_contractor_withdrawal_clearing
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:05/16/25;;
## Updated date:05/16/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "PK - Surrogate of platform_withdrawal_id, platform_reconciliation_id, source and netsuite_unique_key"
  }

  dimension: platform_withdrawal_id {
    type: string
    group_label: "Platform Attributes"
    sql: ${TABLE}.platform_withdrawal_id ;;
    description: "Platform invoice id"
  }

  dimension: platform_financial_transaction_id {
    type: string
    group_label: "Platform Attributes"
    sql: ${TABLE}.platform_financial_transaction_id ;;
    description: "Platform financial transaction id"
  }

  dimension: platform_reconciliation_id {
    type: string
    group_label: "Platform Attributes"
    sql: ${TABLE}.platform_reconciliation_id ;;
    description: "TMS Reconciliation ID"
  }

  dimension: ns_journal_entry_id {
    type: string
    group_label: "Netsuite Attributes"
    sql: ${TABLE}.ns_journal_entry_id ;;
    description: "NetSuite journal entry id"
  }

  dimension: match_case_description {
    type: string
    group_label: "Comparison Attributes"
    sql: ${TABLE}.match_case_description ;;
    description: "Describes matching between platform and netsuite"
  }

  dimension: source {
    type: string
    sql: ${TABLE}.source ;;
    group_label: "Platform Attributes"
    description: "Source of the withdrawal from platform"
  }

  dimension: ns_transaction_id {
    type: string
    group_label: "Netsuite Attributes"
    sql: ${TABLE}.ns_transaction_id ;;
    description: "NetSuite transaction id"
  }

  dimension: ns_link_to_inv_invoice_id {
    type: string
    group_label: "Netsuite Attributes"
    sql: ${TABLE}.ns_link_to_inv_invoice_id ;;
    description: "NetSuite link to invoice"
  }

  dimension: ns_external_id {
    type: string
    group_label: "Netsuite Attributes"
    sql: ${TABLE}.ns_external_id ;;
    description: "NetSuite external id"
  }

  dimension: ns_external_id_prefix {
    type: string
    group_label: "Netsuite Attributes"
    sql: ${TABLE}.ns_external_id_prefix ;;
    description: "External id prefix - string before the ':'"
  }

  dimension: ns_external_id_suffix {
    type: string
    group_label: "Netsuite Attributes"
    sql: ${TABLE}.ns_external_id_suffix ;;
    description: "External id prefix - string after the ':' - null if no ':'"
  }

  dimension: ns_memo {
    type: string
    group_label: "Netsuite Attributes"
    sql: ${TABLE}.ns_memo ;;
    description: "Transaction line text field, might contain invoice_id or transaction detail"
  }

  dimension: ns_created_by_email {
    type: string
    group_label: "Netsuite Attributes"
    sql: ${TABLE}.ns_created_by_email ;;
    description: "NS employee email"
  }

  dimension: platform_amount_usd {
    type: number
    group_label: "Platform Attributes"
    value_format_name: decimal_2
    sql: ${TABLE}.platform_amount_usd ;;
    description: "Platform amount usd"
  }

  dimension: platform_amount_lc {
    type: number
    group_label: "Platform Attributes"
    value_format_name: decimal_2
    sql: ${TABLE}.platform_amount_lc ;;
    description: "Platform amount lc"
  }

  dimension: ns_amount_usd {
    type: number
    group_label: "Netsuite Attributes"
    value_format_name: decimal_2
    sql: ${TABLE}.ns_amount_usd ;;
    description: "Amount for the transaction in USD"
  }

  dimension: ns_amount_lc {
    type: number
    group_label: "Netsuite Attributes"
    value_format_name: decimal_2
    sql: ${TABLE}.ns_amount_lc ;;
    description: "Amount for the transaction in local currency"
  }

  dimension: diff_usd {
    type: number
    value_format_name: decimal_2
    group_label: "Comparison Attributes"
    sql: ${TABLE}.diff_usd ;;
    description: "Diff in USD"
  }

  dimension: abs_diff_usd {
    type: number
    value_format_name: decimal_2
    group_label: "Comparison Attributes"
    sql: ${TABLE}.abs_diff_usd ;;
    description: "Abs diff is USD"
  }

  dimension: tms_is_reconciled {
    type: yesno
    sql: ${TABLE}.tms_is_reconciled ;;
    group_label: "Platform Attributes"
    description: "Boolean indicating if the withdrawal is reconciled on tms"
  }

  dimension: is_amount_consistent {
    type: yesno
    sql: ${TABLE}.is_amount_consistent ;;
    group_label: "Comparison Attributes"
    description: "Boolean indicates if the diff in USD is lower than 5 USD"
  }

  dimension: ns_is_ns_automated_creation {
    type: yesno
    group_label: "Netsuite Attributes"
    sql: ${TABLE}.ns_is_ns_automated_creation ;;
    description: "Boolean, checks if transaction line was automated or manual"
  }

  dimension_group: ns_transaction {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.ns_transaction_date ;;
    description: "Transaction date"
  }

  dimension_group: ns_posting {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.ns_posting_date ;;
    description: "Date when transactions are posted in NetSuite, period in which the journal entry (JE) impacts the balance sheet"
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
    sql: ${TABLE}.platform_at ;;
    description: "Platform timestamp"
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
