view: deposit_liabilities {
  sql_table_name: dbt_finance.deposit_liabilities ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'AARON_HOCKEY' ;;
## Created date:11/22/23;;
## Updated date:02/08/24;;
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
    group_label: " IDs"
    primary_key: yes
    sql: ${TABLE}.deposits_liability_key ;;
    description: "Surrogate key generated from contract_id and invoice_id"
  }

  dimension: contract_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.contract_id ;;
    description: "Numerical contract D from Deel platform"
  }

  dimension: contract_oid {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.contract_oid ;;
    description: "Hashed ID for the contract, used on Deel Platform"
  }

  dimension: invoice_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.invoice_id ;;
    description: "Invoice ID from deel public invoices"
  }

  dimension: hourly_report_id {
    type: string
    group_label: " IDs"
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
    type: number
    sql: ${TABLE}.invoice_amount ;;
    description: "transactional value"
  }

  dimension: organization_id  {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.organization_id ;;
    description: "organization id"
  }

  dimension: legal_entity_id {
    type: number
    group_label: " IDs"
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
    type: number
    sql: ${TABLE}.payment_amount ;;
    description: "transactional amount of payment"
  }

  dimension: fx_rate {
    type: number
    sql: ${TABLE}.fx_rate ;;
    description: "fx rate generated on a daily basis from int_forex model"
  }

  dimension: amount_usd {
    type: number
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

  dimension: is_contract_refunded_off_platform {
    type: yesno
    sql: ${TABLE}.is_contract_refunded_off_platform ;;
    description: "whether or not the contract for the deposit/refund was refunded off platform"
  }

  dimension: is_money_received_at_missing {
    type: yesno
    sql: ${TABLE}.is_money_received_at_missing ;;
    description: "whether or not money received at info (i.e. transacted date) is null"
  }

  dimension: is_standard_eor_deposit {
    type: yesno
    sql: ${TABLE}.is_standard_eor_deposit ;;
    description: "whether or not the EOR deposit invoice contains 'standard' deposit line items. Note, an invoice can have both 'standard' and 'severance' line items. This is 'NO' for refunds and all other deposit types, e.g. Shield, GP."
  }

  dimension: is_severance_eor_deposit {
    type: yesno
    sql: ${TABLE}.is_severance_eor_deposit ;;
    description: "whether or not the EOR deposit invoice contains 'severance' deposit line items. Note, an invoice can have both 'standard' and 'severance' line items. This is 'NO' for refunds and all other deposit types, e.g. Shield, GP."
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

#}

}
