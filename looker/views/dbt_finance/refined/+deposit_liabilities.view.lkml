include: "/looker/views/dbt_finance/base/deposit_liabilities.view.lkml"

view: +deposit_liabilities {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Henrique AKio' ;;
## Created date:2023/12/26;;
## Updated date:2023/12/26;;
## Description:'';;

#}

##################
#---PARAMETERS---#
##################

#{
#}

##################
#------SETS------#
##################

#{
## Add issued date and paid date
  set: detail {
    fields: [
      invoice_id,
      parent_invoice_id,
      contract_id,
      contract_oid,
      organization_id,
      organization_name,
      sender_dim_legal_entity.legal_entity_name,
      sender_dim_legal_entity.legal_entity_id,
      fintech__margin_payin.financial_transaction_id,
      fintech__margin_payin.financial_account_id,
      fintech__margin_payin.reconciliation_id,
      fintech__margin_payin.netsuite_journal_entry_id,
      fintech__margin_payin.payment_method,
      fintech__margin_payin.provider,
      fintech__margin_payin.name,
      fintech__margin_payin.account_currency,
      withdrawals.transaction_id,
      withdrawals.payment_method,
      withdrawals.used_psp,
      withdrawals.type,
      withdrawals.payment_provider,
      withdrawals.acccount_number,
      parent_fact_transactions.used_psp,
      child_fact_transactions.used_psp,
      transaction_type,
      type,
      deposit_currency,
      amount,
      amount_usd,
      payment_currency,
      payment_amount,
      fact_invoices.issued_time,
      fact_invoices.paid_time,
      fact_invoices.money_received_time,
      fact_invoices.updated_time
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

#}

##################
#----MEASURES----#
##################

#{
  measure: sum_amount_lc {
    type: sum
    sql: ${TABLE}.amount;;
    description: "transactional value in local currency"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_amount_usd {
    type: sum
    label: " Sum Amount USD (Today FX)"
    sql: ${amount_usd};;
    description: "transactional value in USD calculated with current daily fx rates"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_invoice_amount_usd {
    type: sum
    label: " Sum Invoice Amount USD"
    sql: ${invoice_amount_usd};;
    description: "transactional value in USD"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_deposit_amount_lc {
    type: sum
    filters: [transaction_type: "deposit"]
    sql: ${TABLE}.amount;;
    description: "sum_deposit_amount in contract currency"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_refund_amount_lc {
    type: sum
    filters: [transaction_type: "refund"]
    sql: ${TABLE}.amount;;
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
