view: reconciliation_contractor_union {
  sql_table_name:
   -- if dev -- dev_analytics.accounting.reconciliation_contractor_union
   -- if prod -- analytics.accounting.reconciliation_contractor_union
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:06/17/25;;
## Updated date:06/17/25;;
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
    description: "Unique key generated from transaction_id, invoice_id, ns_journal_entry_id, paid_date, ns_transaction_date."
  }

  dimension: upstream_unique_key {
    type: string
    sql: ${TABLE}.upstream_unique_key ;;
    description: "Unique key from the upstream models"
  }

  dimension: direction {
    type: string
    sql: ${TABLE}.direction ;;
    description: "Direction of the transaction: pay_in or pay_out"
  }

  dimension: contract_id {
    type: string
    sql: ${TABLE}.contract_id ;;
    description: "ID of the contract"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Related id to the organization table. Unique identifier of an organization"
  }

  dimension: ns_journal_entry_id {
    type: string
    sql: ${TABLE}.ns_journal_entry_id ;;
    description: "NetSuite journal entry id"
  }

  dimension: ns_transaction_id {
    type: string
    sql: ${TABLE}.ns_transaction_id ;;
    description: "NetSuite transaction id"
  }

  dimension: ns_profile_id {
    type: string
    sql: ${TABLE}.ns_profile_id ;;
    description: "Profile_id from netsuite"
  }

  dimension: ns_external_id {
    type: string
    sql: ${TABLE}.ns_external_id ;;
    description: "NetSuite external id"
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

  dimension: source {
    type: string
    sql: ${TABLE}.source ;;
    description: "Describes from which type of reconciliation this records is coming from."
  }

  dimension: match_case_description {
    type: string
    sql: ${TABLE}.match_case_description ;;
    description: "Describes the matching case between platform data and NetSuite data based on date and amount comparisons"
  }

  dimension: amount_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.amount_usd ;;
    description: "Transaction amount in USD"
  }

  dimension: ns_amount_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.ns_amount_usd ;;
    description: "NS journal entry amount in USD"
  }

  dimension: diff_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.diff_usd ;;
    description: "Difference between NS and platform amount, in USD"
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

#}

}
