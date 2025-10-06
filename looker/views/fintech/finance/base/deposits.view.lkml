view: deposits {
  sql_table_name:
    -- if dev -- dev_analytics.finance.deposits
    -- if prod -- analytics.finance.deposits
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Mariia Khafizova' ;;
## Created date:08/20/25;;
## Updated date:09/04/25;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      contract_id,
      invoice_id,
      transaction_type,
      type,
      deposit_type
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: deposits_key {
    type: string
    group_label: " IDs"
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate key generated from contract_id and invoice_id"
  }

  dimension: contract_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.contract_id ;;
    description: "Numerical ID of the contract related to the deposit or refund"
  }

  dimension: invoice_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.invoice_id ;;
    description: "Unique identifier for the invoice related to the deposit or refund"
  }

  dimension: parent_invoice_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.parent_invoice_id ;;
    description: "Parent invoice associated with the current invoice, when applicable"
  }

  dimension: refund_for_invoice_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.refund_for_invoice_id ;;
    description: "Deposit invoice_id of the refund"
  }

  dimension: organization_id  {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.organization_id ;;
    description: "Identifier for the organization responsible for the invoice"
  }

  dimension: recipient_legal_entity_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.recipient_legal_entity_id ;;
    description: "ID of the legal entity that received the deposit or refund"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "Type of deposit or refund (e.g. eor, gp, shield)"
  }

  dimension: contract_aggregation {
    type: string
    sql: ${TABLE}.contract_aggregation ;;
    description: "Definition from contract_type_main enriched with shielded (cor), negative contract_ids (fee) etc"
  }

  dimension: contract_name {
    type: string
    sql: ${TABLE}.contract_name ;;
    description: "Name given to this contract, sometimes can be the name of the worker"
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "Name of the organization responsible for the invoice"
  }

  dimension: recipient_legal_entity_name {
    type: string
    sql: ${TABLE}.recipient_legal_entity_name ;;
    description: "Name of the legal entity that received the deposit or refund"
  }

  dimension: data_source {
    type: string
    sql: ${TABLE}.data_source ;;
    description: "Source from which the transaction was derived (e.g. hourly_report, credit_note)"
  }

  dimension: data_description {
    type: string
    sql: ${TABLE}.data_description ;;
    description: "Explains the logic applied to capture deposit/refund event"
  }

  dimension: transaction_type {
    type: string
    sql: ${TABLE}.transaction_type ;;
    description: "Classifies whether the row represents a deposit or a refund"
  }

  dimension: deposit_type {
    type: string
    sql: ${TABLE}.deposit_type ;;
    description: "Subtype of the deposit (e.g. standard, severance, double_refund_repayment)"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Currency used in the original transaction"
  }

  dimension: payment_currency {
    type: string
    sql: ${TABLE}.payment_currency ;;
    description: "Currency in which the payment was made"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Status of the invoice related to the deposit or refund"
  }

  dimension: refund_source_deposit_status {
    type: string
    sql: ${TABLE}.refund_source_deposit_status ;;
    description: "Status of the refund_for_invoice_id"
  }

  dimension: contract_status {
    type: string
    sql: ${TABLE}.contract_status ;;
    description: "Status of the contract related to the deposit or refund"
  }

  dimension: amount {
    type: number
    group_label: " LC"
    value_format_name: decimal_2
    label: "Amount LC"
    sql: ${TABLE}.amount ;;
    description: "Value of the deposit or refund in the original currency"
  }

  dimension: amount_usd {
    type: number
    group_label: " USD"
    value_format_name: decimal_2
    label: "Amount USD"
    sql: ${TABLE}.amount_usd ;;
    description: "Value of the deposit or refund converted to USD"
  }

  dimension: is_refunded_off_platform {
    type: yesno
    sql: ${TABLE}.is_refunded_off_platform ;;
    description: "Indicates whether the deposit was refunded outside of the Deel platform"
  }

  dimension: is_from_client_balance {
    type: yesno
    sql: ${TABLE}.is_from_client_balance ;;
    description: "Indicates whether the deposit transaction was done through the client balance"
  }

  dimension: is_matching_type {
    type: yesno
    sql: ${TABLE}.is_matching_type ;;
    description: "Boolean, True when type of deposit/refund matches contract's contract_aggregation (EOR, GP or IC)"
  }

  dimension_group: refund_for_contract_termination_from {
    type: time
    description: "Date after which deposit's refunds from contract end are expected"
    timeframes: [date, week, month, quarter, year]
    sql: ${TABLE}.refund_for_contract_termination_from_date ;;
  }

  dimension_group: issued {
    type: time
    description: "When the invoice was issued"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.issued_at ;;
  }

  dimension_group: accounting_transaction {
    type: time
    description: "Date used in NS for the posting date"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.accounting_transaction_at ;;
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
