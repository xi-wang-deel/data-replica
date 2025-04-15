include: "../base/deposit_liabilities.view.lkml"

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
  parameter: amount_usd_parameter_filter {
    description: ""
    type: string
    allowed_value: { value: "Invoice Amount USD" }
    allowed_value: { value: "Todays FX - Amount USD" }
    allowed_value: { value: "2023-12 - Amount USD" }
    allowed_value: { value: "2024-03 - Amount USD" }
    allowed_value: { value: "2024-06 - Amount USD" }
    allowed_value: { value: "2024-09 - Amount USD" }
    allowed_value: { value: "2024-12 - Amount USD" }
  }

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
      ${transacted_date} >= {% parameter balance_sheet_from_date %}
      and ${transacted_date} < {% parameter balance_sheet_to_date %}
    ;;
    description: "Use this field to select the Balance Sheet date range (min - max)"
  }

  dimension: is_balance_sheet_as_of_date {
    type: yesno
    group_label: " Balance Sheet Filter"
    sql:
      ${transacted_date} < {% parameter balance_sheet_as_of_date %}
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
      sum_amount_usd,
      sum_invoice_amount_usd,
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
    sql: ${TABLE}.amount;;
    description: "transactional value in local currency"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_amount_usd {
    type: sum
    group_label: " USD"
    label: " Sum Amount USD (Today FX)"
    sql: ${amount_usd};;
    description: "transactional value in USD calculated with current daily fx rates"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_invoice_amount_usd_fx_2023_12 {
    type: sum
    group_label: " USD"
    label: " Sum Amount USD (2023-12 FX)"
    sql: ${invoice_amount_usd_fx_2023_12};;
    description: "Transactional value in USD calculated with current 2023-12-31 FX rates"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_invoice_amount_usd_fx_2024_03 {
    type: sum
    group_label: " USD"
    label: " Sum Amount USD (2024-03 FX)"
    sql: ${invoice_amount_usd_fx_2024_03};;
    description: "Transactional value in USD calculated with current 2024-03-31 FX rates"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_invoice_amount_usd_fx_2024_06 {
    type: sum
    group_label: " USD"
    label: " Sum Amount USD (2024-06 FX)"
    sql: ${invoice_amount_usd_fx_2024_06};;
    description: "Transactional value in USD calculated with current 2024-06-30 FX rates"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_invoice_amount_usd_fx_2024_09 {
    type: sum
    group_label: " USD"
    label: " Sum Amount USD (2024-09 FX)"
    sql: ${invoice_amount_usd_fx_2024_09};;
    description: "Transactional value in USD calculated with current 2024-09-30 FX rates"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_invoice_amount_usd_fx_2024_12 {
    type: sum
    group_label: " USD"
    label: " Sum Amount USD (2024-12 FX)"
    sql: ${invoice_amount_usd_fx_2024_12};;
    description: "Transactional value in USD calculated with current 2024-12-31 FX rates"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_invoice_amount_usd {
    type: sum
    group_label: " USD"
    label: " Sum Invoice Amount USD"
    sql: ${invoice_amount_usd};;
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
    sql: ${TABLE}.invoice_amount_usd_todays_fx_rate;;
    description: "sum_deposit_amount converted to USD with daily rates"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_refund_amount_usd {
    type: sum
    group_label: " USD"
    filters: [transaction_type: "refund"]
    sql: ${TABLE}.invoice_amount_usd_todays_fx_rate;;
    description: "sum_refund_amount converted to USD with daily rates"
    value_format_name: negative_million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: amount_usd_parameter {
    type: number
    description: "Invoice amount selection"
    value_format_name: million_thousand_value_format
    sql:
    CASE
      WHEN {% parameter amount_usd_parameter_filter %} = 'Invoice Amount USD' THEN ${sum_invoice_amount_usd}
      WHEN {% parameter amount_usd_parameter_filter %} = 'Todays FX - Amount USD' THEN ${sum_amount_usd}
      WHEN {% parameter amount_usd_parameter_filter %} = '2023-12 - Amount USD' THEN ${sum_invoice_amount_usd_fx_2023_12}
      WHEN {% parameter amount_usd_parameter_filter %} = '2024-03 - Amount USD' THEN ${sum_invoice_amount_usd_fx_2024_03}
      WHEN {% parameter amount_usd_parameter_filter %} = '2024-06 - Amount USD' THEN ${sum_invoice_amount_usd_fx_2024_06}
      WHEN {% parameter amount_usd_parameter_filter %} = '2024-09 - Amount USD' THEN ${sum_invoice_amount_usd_fx_2024_09}
      WHEN {% parameter amount_usd_parameter_filter %} = '2024-12 - Amount USD' THEN ${sum_invoice_amount_usd_fx_2024_12}
    END ;;
  }
#}

}
