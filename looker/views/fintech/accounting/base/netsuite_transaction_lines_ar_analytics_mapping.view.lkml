view: netsuite_transaction_lines_ar_analytics_mapping {
  sql_table_name: 
   -- if dev -- dev_analytics.accounting.netsuite_transaction_lines_ar_analytics_mapping
   -- if prod -- analytics.accounting.netsuite_transaction_lines_ar_analytics_mapping
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'MATTIA_BOLOGNESI' ;;
## Created date:09/26/25;;
## Updated date:09/26/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: unique_key {
    type: string
    primary_key: yes
    group_label: "IDs"
    sql: ${TABLE}.unique_key ;;
    description: "Unique_key"
  }

  dimension: invoice_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.invoice_id ;;
    description: "Primary key"
  }

  dimension: transaction_line_invoice_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.transaction_line_invoice_id ;;
    description: "Transaction line invoice id"
  }

  dimension: journal_entry_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.journal_entry_id ;;
    description: "NetSuite journal entry id"
  }

  dimension: transaction_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.transaction_id ;;
    description: "NetSuite transaction id"
  }

  dimension: reconciliation_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.reconciliation_id ;;
    description: "NetSuite reconciliation id"
  }

  dimension: manual_transaction_pair_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.manual_transaction_pair_id ;;
    description: "Custom field indicating manual matching JE"
  }

  dimension: external_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.external_id ;;
    description: "NetSuite external id"
  }

  dimension: deel_platform_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.deel_platform_id ;;
    description: "Unique identifier to link to an admin event"
  }

  dimension: sender_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.sender_id ;;
    description: "Unique identifier for the sender.
It's created on analytics, it does not exist in the raw data"
  }

  dimension: receiver_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.receiver_id ;;
    description: ""
  }

  dimension: original_credited_invoice_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.original_credited_invoice_id ;;
    description: "NS origina credit notes invoice id"
  }
  
  dimension: organization_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.organization_id ;;
    description: "Unique identifier for the organization"
  }
  
  dimension: organization_name {
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "Name of the organization"
  }

  dimension: tms_explanation {
    type: string
    sql: ${TABLE}.tms_explanation ;;
    description: "Reconciliation explanation"
  }

  dimension: credit_note_status {
    type: string
    sql: ${TABLE}.credit_note_status ;;
    description: "Status of the credit note"
  }
  
  dimension: credit_note_type {
    type: string
    sql: ${TABLE}.credit_note_type ;;
    description: "Type of the credit note"
  }

  dimension: analytics_ns_mapping {
    type: string
    sql: ${TABLE}.analytics_ns_mapping ;;
    description: "NS mapping categorization for AR"
  }

  dimension: memo {
    type: string
    sql: ${TABLE}.transaction_line_memo ;;
    description: "Transaction line text field, might contain invoice_id or transaction detail"
  }

  dimension: created_by_email {
    type: string
    sql: ${TABLE}.created_by_email ;;
    description: "NS employee email"
  }

  dimension: tms_platform_type {
    type: string
    sql: ${TABLE}.tms_platform_type ;;
    description: "Describes the admin event type"
  }

  dimension: transaction_subsidiary_name {
    type: string
    sql: ${TABLE}.transaction_subsidiary_name ;;
    description: "Name of the subsidiary where the transaction was recorded"
  }

  dimension: amount_lc {
    type: number
    sql: ${TABLE}.amount_lc ;;
    description: "Amount for the transaction in local currency"
  }

  dimension: amount_usd {
    type: number
    sql: ${TABLE}.amount_usd ;;
    description: "Amount for the transaction in USD"
  }

  dimension: is_manual_transaction_matching {
    type: yesno
    sql: ${TABLE}.is_manual_transaction_matching ;;
    description: "Custom boolean field indicating if JE has been manually matched"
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

  dimension_group: transaction_created {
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
    sql: ${TABLE}.transaction_created_at ;;
    description: "Creation timestamp of the transaction in Netsuite "
  }

  dimension: reversal_date {
    type: date
    sql: ${TABLE}.reversal_date ;;
    description: "TBD"
  }

#}

}