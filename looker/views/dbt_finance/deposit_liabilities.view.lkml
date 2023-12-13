view: deposit_liabilities {
  sql_table_name: dbt_finance.deposit_liabilities ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'AARON_HOCKEY' ;;
## Created date:11/22/23;;
## Updated date:11/22/23;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      contract_id,
      contract_oid,
      invoice_id,
      transaction_type,
      type

    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: deposits_liability_key {
    type: string
    sql: ${TABLE}.deposits_liability_key ;;
    description: "Surrogate key generated from contract_id and invoice_id"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Numerical contract D from Deel platform"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Hashed ID for the contract, used on Deel Platform"
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}.invoice_id ;;
    description: "Invoice ID from deel public invoices"
  }

  dimension: hourly_report_id {
    type: string
    sql: ${TABLE}.hourly_report_id ;;
    description: ""
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "this will be helpful for downstream models - set to GP for all EOR related deposits and refunds"
  }

  dimension: transaction_type {
    type: string
    sql: ${TABLE}.transaction_type ;;
    description: "deposit of refund"
  }

  dimension: deposit_currency {
    type: string
    sql: ${TABLE}.deposit_currency ;;
    description: "Payment currency of the contract"
  }

  dimension: invoice_amount {
    type: string
    sql: ${TABLE}.invoice_amount ;;
    description: "transactional value"
  }

  dimension: organization_id  {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "organization id"
  }

  dimension: legal_entity_id {
    type: string
    sql: ${TABLE}.legal_entity_id ;;
    description: "legal entity id"
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "organization name"
  }

  dimension: legal_entity_name  {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "legal entity name"
  }

  dimension: payment_currency {
    type: string
    sql: ${TABLE}.payment_currency ;;
    description: "currency that the payment was made in"
  }

  dimension: payment_amount  {
    type: string
    sql: ${TABLE}.payment_amount ;;
    description: "transactional amount of payment"
  }

  dimension: fx_rate {
    type: string
    sql: ${TABLE}.fx_rate ;;
    description: "fx rate generated on a daily basis from int_forex model"
  }

  dimension: amount_usd {
    type: string
    sql: ${TABLE}.invoice_amount_usd_todays_fx_rate ;;
    description: "invoice amount converted to USD amount based current daily forex rates"
  }

  dimension: contract_name {
    type: string
    sql: ${TABLE}.contract_name ;;
    description: "Name of individual on the contract"
  }

  dimension: contract_status {
    type: string
    sql: ${TABLE}.contract_status ;;
    description: "status of contract"
  }

  dimension_group: transacted {
    type: time
    description: "transacted date"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.transacted_date ;;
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

  measure: sum_amount_lc {
    type: sum
    sql: ${TABLE}.invoice_amount;;
    description: "transactional value in local currency"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_amount_usd {
    type: sum
    sql: ${TABLE}.invoice_amount_usd_todays_fx_rate;;
    description: "transactional value in USD calculated with current daily fx rates"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_deposit_amount_lc {
    type: sum
    filters: [transaction_type: "deposit"]
    sql: ${TABLE}.invoice_amount;;
    description: "sum_deposit_amount in contract currency"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_refund_amount_lc {
    type: sum
    filters: [transaction_type: "refund"]
    sql: ${TABLE}.invoice_amount;;
    description: "sum_refund_amount in contract currency"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_deposit_amount_usd {
    type: sum
    filters: [transaction_type: "deposit"]
    sql: ${TABLE}.invoice_amount_usd_todays_fx_rate;;
    description: "sum_deposit_amount converted to USD with daily rates"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_refund_amount_usd {
    type: sum
    filters: [transaction_type: "refund"]
    sql: ${TABLE}.invoice_amount_usd_todays_fx_rate;;
    description: "sum_refund_amount converted to USD with daily rates"
    value_format_name: negative_million_thousand_value_format
    drill_fields: [detail*]
  }

#}

}
