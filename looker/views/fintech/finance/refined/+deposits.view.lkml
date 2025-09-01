include: "../base/deposits.view.lkml"

view: +deposits {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Mariia Khafizova' ;;
## Created date:2025/08/20;;
## Updated date:2025/08/29;;
## Description:'';;

#}

##################
#---PARAMETERS---#
##################

#{
  parameter: balance_sheet_from_date {
    type: date
    group_label: " Balance Sheet Filter"
    label: "[Date Range] Balance Sheet from date (>=)"
    description: "Use this field to select the Balance Sheet from date"
  }

  parameter: balance_sheet_to_date {
    type: date
    group_label: " Balance Sheet Filter"
    label: "[Date Range] Balance Sheet to date (<)"
    description: "Use this field to select the Balance Sheet to date"
  }

  parameter: balance_sheet_as_of_date {
    type: date
    group_label: " Balance Sheet Filter"
    label: "[As of] Balance Sheet as of date (<)"
    description: "Use this field to select the Balance Sheet as of date"
  }

  dimension: is_balance_sheet_date_range {
    type: yesno
    group_label: " Balance Sheet Filter"
    sql:
      ${accounting_transaction_date} >= {% parameter balance_sheet_from_date %}
      and ${accounting_transaction_date} < {% parameter balance_sheet_to_date %}
    ;;
    description: "Use this field to select the Balance Sheet date range (min - max)"
  }

  dimension: is_balance_sheet_as_of_date {
    type: yesno
    group_label: " Balance Sheet Filter"
    sql:
      ${accounting_transaction_date} < {% parameter balance_sheet_as_of_date %}
    ;;
    description: "Use this field to select the Balance Sheet as of date"
  }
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
      refund_for_invoice_id,
      contract_id,
      organization_id,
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
      currency,
      amount,
      amount_usd,
      payment_currency,
      sum_amount_usd,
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
    group_label: " LC"
    label: " Sum Amount LC"
    sql: ${amount};;
    description: "transactional value in local currency"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_amount_usd {
    type: sum
    group_label: " USD"
    label: " Sum Amount USD"
    sql: ${amount_usd};;
    description: "transactional value in USD"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_deposit_amount_lc {
    type: sum
    group_label: " LC"
    filters: [transaction_type: "deposit"]
    sql: ${TABLE}.amount;;
    description: "sum_deposit_amount in contract currency"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_refund_amount_lc {
    type: sum
    group_label: " LC"
    filters: [transaction_type: "refund"]
    sql: ${TABLE}.amount;;
    description: "sum_refund_amount in contract currency"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_deposit_amount_usd {
    type: sum
    group_label: " USD"
    filters: [transaction_type: "deposit"]
    sql: ${TABLE}.amount_usd;;
    description: "sum_deposit_amount in USD"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_refund_amount_usd {
    type: sum
    group_label: " USD"
    filters: [transaction_type: "refund"]
    sql: ${TABLE}.amount_usd;;
    description: "sum_refund_amount in USD"
    value_format_name: negative_million_thousand_value_format
    drill_fields: [detail*]
  }
#}

}
