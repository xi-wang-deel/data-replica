view: rpt_eor_reconciliation {
  label: "rpt_eor_reconciliation"
  sql_table_name:
   -- if dev -- dev_analytics.rpt_payroll.rpt_eor_reconciliation
   -- if prod -- analytics.rpt_payroll.rpt_eor_reconciliation
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 10/01/24;;
## Updated date:10/01/24;;
## Description: 'looker model with reconciliation data between g2n and invice';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: first_day_of_month {
    type: date
    sql: ${TABLE}.first_day_of_month ;;
    description: "Represents the first day of the month in the date format yyyy-mm-dd"
  }

  dimension: contract_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.contract_id ;;
    description: "Contract identification"
  }

  dimension: contract_oid {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.contract_oid ;;
    description: "Hashed ID for the contract, used on Deel Platform"
  }

  dimension: payroll_legal_entity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "Legal entity identification"
  }

  dimension: legal_entity_name {
    type: string
    group_label: "Payroll and Entity Information"
    sql: ${TABLE}.legal_entity_name ;;
    description: "Legal entity name"
  }

  dimension: g2n_report_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.g2n_report_id ;;
    description: "G2N report identification"
  }

  dimension: g2n_report_item_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.g2n_report_item_id ;;
    description: "FK to public.g2n_report_item database. Identifies the contract for a specific G2N report"
  }

  dimension: payroll_event_external_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_event_external_id ;;
    description: "Payroll cycle identification"
  }

  dimension: payroll_event_type {
    type: string
    group_label: "Payroll and Entity Information"
    sql: ${TABLE}.payroll_event_type ;;
    description: "Type of payroll cycle. It could be REGULAR or OFF CYCLE"
  }

  dimension: cycle_start_date {
    type: date
    group_label: "Payroll and Entity Information"
    sql: ${TABLE}.cycle_start_date ;;
    description: "First date of the payroll cycle"
  }

  dimension: cycle_end_date {
    type: date
    group_label: "Payroll and Entity Information"
    sql: ${TABLE}.cycle_end_date ;;
    description: "Last date of the payroll cycle"
  }

  dimension: invoice_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.invoice_id ;;
    description: "Invoice identification"
  }

  dimension: invoice_oid {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.invoice_oid ;;
    description: "Hashed ID for the invoice, used on Deel Platform"
  }

  dimension: invoice_currency {
    type: string
    group_label: "Invoice Information"
    sql: ${TABLE}.invoice_currency ;;
    description: "Currency of the invoice"
  }

  dimension: invoice_currency_fx_rate {
    type: number
    group_label: "Invoice Information"
    sql: ${TABLE}.invoice_currency_fx_rate ;;
    description: "FX rate of the invoice currency and USD"
  }

  dimension: is_invoice_paid {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_invoice_paid ;;
    description: "TRUE if the invoice was paid"
  }

  dimension_group: invoice_paid_at {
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
    sql: ${TABLE}.invoice_paid_at ;;
    description: "Timestamp when the invoice was paid"
  }

  dimension_group: invoice_issued_at {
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
    sql: ${TABLE}.invoice_issued_at ;;
    description: "Date when the invoice was issued"
  }


  dimension: invoice_component_type {
    type: string
    group_label: "Invoice Information"
    sql: ${TABLE}.invoice_component_type ;;
    description: "Component of the invoice. 'TOTAL' represents the sum of all invoice components"
  }

  dimension: invoice_component_amount {
    type: number
    group_label: "Invoice Information"
    sql: ${TABLE}.invoice_component_amount ;;
    description: "Invoice component amount. For TOTAL, it is the invoice amount"
  }

  dimension: g2n_amount {
    type: number
    group_label: "Payroll and Entity Information"
    sql: ${TABLE}.g2n_amount ;;
    description: "The amount employer should be invoices for a specific cycle"
  }

  dimension: g2n_funding_amount {
    type: number
    group_label: "Payroll and Entity Information"
    sql: ${TABLE}.g2n_funding_amount ;;
    description: "The funding amount included in G2N report"
  }

  dimension: diff_invoice_g2n {
    type: number
    group_label: "Reconciliation Fields"
    sql: ${TABLE}.diff_invoice_g2n ;;
    description: "Difference between the invoice component and g2n component, in local currency"
  }

  dimension: diff_invoice_g2n_funding {
    type: number
    group_label: "Reconciliation Fields"
    sql: ${TABLE}.diff_invoice_g2n_funding ;;
    description: "Difference between the invoice component and g2n funding amount, in local currency"
  }

  dimension: diff_invoice_g2n_usd {
    type: number
    group_label: "Reconciliation Fields"
    sql: ${TABLE}.diff_invoice_g2n_usd ;;
    description: "Difference between the invoice component and g2n component, in USD"
  }

  dimension: diff_invoice_g2n_funding_usd {
    type: number
    group_label: "Reconciliation Fields"
    sql: ${TABLE}.diff_invoice_g2n_funding_usd ;;
    description: "Difference between the invoice component and g2n funding amount, in USD"
  }

  dimension: reconciliation_status {
    type: string
    group_label: "Reconciliation Fields"
    sql: ${TABLE}.reconciliation_status ;;
    description: "Status of the difference between invoice component and g2n component.
    'invoiced_correctly' means that the invoice is at the same value as the g2n,
    'over_invoiced' for invoices with a value higher than the G2N and
    'under_invoiced' for invoices with a value lower than the G2N"
  }

  dimension: funding_reconciliation_status {
    type: string
    group_label: "Reconciliation Fields"
    sql: ${TABLE}.funding_reconciliation_status ;;
    description: "Status of the difference between invoice component and g2n funding amount.
    'invoiced_correctly' means that the invoice is at the same value as the g2n,
    'over_invoiced' for invoices with a value higher than the G2N and
    'under_invoiced' for invoices with a value lower than the G2N"
  }

  dimension: is_entity_validated {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_entity_validated ;;
    description: "Boolean field to identify the entity IDs validated in the EOR reconciliation project with accounting ops team"
  }

  dimension: payroll_legal_entity_country_code {
    type: string
    group_label: "Payroll and Entity Information"
    sql: ${TABLE}.payroll_legal_entity_country_code ;;
    description: "Country, in alpha 2 format, of the entity running the payroll"
  }

  dimension: contract_fx_rate {
    type: string
    group_label: "FX fields"
    sql: ${TABLE}.contract_fx_rate ;;
    description: "The FX rate used for currency conversion for contracts with it enabled"
  }

  dimension: contract_fx_conversion_date {
    type: string
    group_label: "FX fields"
    sql: ${TABLE}.contract_fx_conversion_date ;;
    description: "The date of FX rate used for currency conversion for contracts with it enabled"
  }

  dimension: contract_fx_destination_currency {
    label: "Contract currency"
    type: string
    group_label: "FX fields"
    sql: ${TABLE}.contract_fx_destination_currency ;;
    description: "The destination currency of the FX conversion"
  }

  dimension: contract_fx_source_currency {
    type: string
    group_label: "FX fields"
    sql: ${TABLE}.contract_fx_source_currency ;;
    description: "The source currency of the FX conversion"
  }

  dimension: g2n_amount_contract_currency {
    type: string
    group_label: "FX fields"
    sql: ${TABLE}.g2n_amount_contract_currency ;;
    description: "The payroll amount that employer should be invoiced for payroll component described in the invoices"
  }

  dimension: g2n_funding_amount_contract_currency {
    type: string
    group_label: "FX fields"
    sql: ${TABLE}.g2n_funding_amount_contract_currency ;;
    description: "The G2N funding amount in contract currency"
  }

  dimension: client_legal_entity_id {
    type: string
    group_label: "Payroll and Entity Information"
    sql: ${TABLE}.client_legal_entity_id ;;
    description: "The entity id of the EOR client"
  }

  dimension: client_entity_name {
    type: string
    group_label: "Payroll and Entity Information"
    sql: ${TABLE}.client_entity_name ;;
    description: "The name of entity of the EOR client"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_contracts {
    type: count_distinct
    sql: ${contract_oid} ;;
    description: "Count of distinct contracts"
  }

  measure: sum_invoice_amounts {
    type: sum
    group_label: "Amounts"
    value_format_name: decimal_2
    sql: ${invoice_component_amount} ;;
    description: "Sum of invoice component amount"
  }

  measure: sum_g2n_amounts {
    type: sum
    group_label: "Amounts"
    value_format_name: decimal_2
    sql: ${g2n_amount} ;;
    description: "The payroll amount that employer should be invoiced for payroll component described in the invoices for contracts without FX conversion.For contracts with FX conversion, the G2N amount should be converted to the contract currency"
  }

  measure: sum_g2n_amount_contract_currency {
    type: sum
    group_label: "Amounts"
    value_format_name: decimal_2
    sql: ${g2n_amount_contract_currency} ;;
    description: "The payroll amount that employer should be invoiced for payroll component described in the invoices"
  }

  measure: sum_g2n_funding_amounts {
    type: sum
    group_label: "Amounts"
    value_format_name: decimal_2
    sql: ${g2n_funding_amount} ;;
    description: "Sum of g2n funding amount"
  }

  measure: sum_diff {
    type: sum
    group_label: "Difference Metrics"
    value_format_name: decimal_2
    sql: ${diff_invoice_g2n} ;;
    description: "Difference between the invoice component and g2n component, using the contract currency to compare"
  }

  measure: sum_diff_funding {
    type: sum
    group_label: "Difference Metrics"
    value_format_name: decimal_2
    sql: ${diff_invoice_g2n_funding} ;;
    description: "Difference between the invoice component and g2n funding amount, using the contract currency to compare"
  }

  measure: sum_diff_usd {
    type: sum
    group_label: "Difference Metrics"
    value_format_name: decimal_2
    sql: ${diff_invoice_g2n_usd} ;;
    description: "Sum of difference between invoice and g2n, in USD"
  }

  measure: sum_diff_funding_usd {
    type: sum
    group_label: "Difference Metrics"
    value_format_name: decimal_2
    sql: ${diff_invoice_g2n_funding_usd} ;;
    description: "Sum of difference between invoice and g2n funding, in USD"
  }

#}

}
