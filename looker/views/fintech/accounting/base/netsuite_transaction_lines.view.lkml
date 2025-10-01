view: netsuite_transaction_lines {
  sql_table_name:
   -- if dev -- dev_analytics.accounting.netsuite_transaction_lines
   -- if prod -- analytics.accounting.netsuite_transaction_lines
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Antonin Janmot ;;
## Created date: 2025-01-03 ;;
## Updated date: 2025-01-03 ;;
## Description: All NetSuite transaction lines. ;;

#}

############
#---SETS---#
############

#{

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.unique_key ;;
    primary_key: yes
    description: "Unique identifier "
  }

  dimension: account_number {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.account_number ;;
    description: "Netsuite account number"
  }

  dimension: reversal_transaction_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.reversal_transaction_id ;;
    description: "Netsuite transaction_id that pairs the reversal"
  }

  dimension: account_description {
    type: string
    sql: ${TABLE}.account_description ;;
    description: "Netsuite account description"
  }

  dimension: account_name {
    type: string
    sql: ${TABLE}.account_name ;;
    description: "Netsuite account name"
  }

  dimension: account_type {
    type: string
    sql: ${TABLE}.account_type ;;
    description: "Netsuite account type"
  }

  dimension: account_category {
    type: string
    sql: ${TABLE}.account_category ;;
    description: "Netsuite account category"
  }

  dimension: transaction_subsidiary_name {
    type: string
    group_label: " Subsidiary"
    sql: ${TABLE}.transaction_subsidiary_name ;;
    description: "Name of the subsidiary where the transaction was recorded"
  }

  dimension: transaction_subsidiary_full_name {
    type: string
    group_label: " Subsidiary"
    sql: ${TABLE}.transaction_subsidiary_full_name ;;
    description: "Full name of the subsidiary where the transaction was recorded"
  }

  dimension: account_subsidiary_name {
    type: string
    group_label: " Subsidiary"
    sql: ${TABLE}.account_subsidiary_name ;;
    description: "Name of the subsidiary the account is linked to"
  }

  dimension: account_subsidiary_full_name {
    type: string
    group_label: " Subsidiary"
    sql: ${TABLE}.account_subsidiary_full_name ;;
    description: "Full name of the subsidiary the account is linked to"
  }

  dimension: amount_lc {
    type: string
    sql: ${TABLE}.lc_amount ;;
    hidden: yes
    label: "LC Amount"
    value_format_name: usd
    description: "Amount in LC"
  }

  dimension: amount_usd {
    type: string
    sql: ${TABLE}.usd_amount ;;
    hidden: yes
    label: "USD Amount"
    value_format_name: usd
    description: "Amount in USD"
  }

  dimension: subsidiary_currency_amount {
    type: string
    sql: ${TABLE}.subsidiary_currency_amount ;;
    hidden: yes
    label: "Subsidiary Amount"
    value_format_name: usd
    description: "Amount in Subsidiary Currency"
  }

  dimension: fx_rate {
    type: number
    sql: ${TABLE}.fx_rate ;;
    label: "FX Rate"
    value_format: "0.00000"
    description: "FX Rate where USD is the base. E.g. USD Amount * fx_rate = LC Amount."
  }

  dimension: subsidiary_currency_fx_rate {
    type: number
    sql: ${TABLE}.subsidiary_currency_fx_rate ;;
    label: "Subsidiary FX Rate"
    value_format: "0.00000"
    description: "FX Rate of the Subsidiary Currency in secondary book."
  }

  dimension: lc_fx_rate {
    type: number
    sql: ${TABLE}.lc_fx_rate ;;
    label: "LC FX Rate"
    value_format: "0.00000"
    description: "Exchange Rate where LC is the base. E.g. LC Amount * fx_rate = USD Amount. This is the original Exchange Rate field in the NetSuite transaction."
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Symbol of the local currency."
  }

  dimension: subsidiary_currency {
    type: string
    sql: ${TABLE}.subsidiary_currency ;;
    description: "Symbol of the subsidiary currency."
  }

  dimension: reconciliation_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.reconciliation_id ;;
    description: "TMS reconciliation ID"
  }

  dimension: invoice_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.invoice_id ;;
    description: "Invoice id"
  }

  dimension: transaction_line_invoice_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.transaction_line_invoice_id ;;
    description: "Transaction line invoice id"
  }

  dimension: profile_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.profile_id ;;
    description: "Profile id"
  }

  dimension: organization_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.organization_id ;;
    description: "Organization id"
  }

  dimension: internal_org_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.internal_org_id ;;
    description: "Internal org id"
  }

  dimension: entity_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.entity_id ;;
    description: "Entity id"
  }

  dimension: transaction_entity_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.transaction_entity_id ;;
    description: "Transaction Entity id"
  }

  dimension: transaction_entity_name {
    type: string
    sql: ${TABLE}.transaction_entity_name ;;
    description: "Transaction Entity name"
  }

  dimension: vendor_entity_name {
    type: string
    sql: ${TABLE}.vendor_entity_name ;;
    description: "Transaction line vendor entity name"
  }

  dimension: approval_status_name {
    type: string
    sql: ${TABLE}.approval_status_name ;;
    description: "NetSuite approval status name"
  }

  dimension: memo {
    type: string
    sql: ${TABLE}.transaction_line_memo ;;
    description: "Memo"
  }

  dimension: journal_entry_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.journal_entry_id ;;
    description: "Journal entry id"
  }

  dimension: created_by_email {
    type: string
    sql: ${TABLE}.created_by_email ;;
    description: "Email that created the entry"
  }

  dimension: external_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.external_id ;;
    description: "External id"
  }

  dimension: external_id_prefix {
    type: string
    sql: ${TABLE}.external_id_prefix ;;
    description: "External id prefix"
  }

  dimension: external_id_suffix {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.external_id_suffix ;;
    description: "External id suffix"
  }

  dimension: link_to_inv {
    type: string
    sql: ${TABLE}.link_to_inv ;;
    description: "Link to invoice on platform"
  }

  dimension: is_ns_automated_creation {
    type: yesno
    sql: ${TABLE}.is_ns_automated_creation ;;
    description: "Boolean, checks if transaction line was automated or manual"
  }

  dimension: transaction_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.transaction_id ;;
    description: "NetSuite transaction ID."
  }

  dimension_group: transaction {
    type: time
    timeframes: [
      date,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.transaction_date ;;
    description: "NetSuite transaction date."
  }

  dimension_group: reversal {
    type: time
    timeframes: [
      date,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reversal_date ;;
    description: ""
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
#}

##################
#--- MEASURES ---#
##################

#{

#}

}
