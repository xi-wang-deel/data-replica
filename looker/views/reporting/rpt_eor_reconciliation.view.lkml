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
    sql: ${TABLE}.contract_id ;;
    description: "Contract identification"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Hashed ID for the contract, used on Deel Platform"
  }

  dimension: payroll_legal_entity_id {
    type: string
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "Legal entity identification"
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "Legal entity name"
  }

  dimension: g2n_report_id {
    type: string
    sql: ${TABLE}.g2n_report_id ;;
    description: "G2N report identification"
  }

  dimension: g2n_report_item_id {
    type: string
    sql: ${TABLE}.g2n_report_item_id ;;
    description: "FK to public.g2n_report_item database. Identifies the contract for a specific G2N report"
  }

  dimension: payroll_event_external_id {
    type: string
    sql: ${TABLE}.payroll_event_external_id ;;
    description: "Payroll cycle identification"
  }

  dimension: payroll_event_type {
    type: string
    sql: ${TABLE}.payroll_event_type ;;
    description: "Type of payroll cycle. It could be REGULAR or OFF CYCLE"
  }

  dimension: start_plain_date {
    type: date
    sql: ${TABLE}.start_plain_date ;;
    description: "First date of the payroll cycle"
  }

  dimension: end_plain_date {
    type: date
    sql: ${TABLE}.end_plain_date ;;
    description: "Last date of the payroll cycle"
  }

  dimension: invoice_id {
    type: string
    sql: ${TABLE}.invoice_id ;;
    description: "Invoice identification"
  }

  dimension: invoice_oid {
    type: string
    sql: ${TABLE}.invoice_oid ;;
    description: "Hashed ID for the invoice, used on Deel Platform"
  }

  dimension: invoice_currency {
    type: string
    sql: ${TABLE}.invoice_currency ;;
    description: "Currency of the invoice"
  }

  dimension: invoice_currency_fx_rate {
    type: number
    sql: ${TABLE}.invoice_currency_fx_rate ;;
    description: "FX rate of the invoice currency and USD"
  }

  dimension: is_invoice_paid {
    type: yesno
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

  dimension: invoice_component_type {
    type: string
    sql: ${TABLE}.invoice_component_type ;;
    description: "Component of the invoice. 'TOTAL' represents the sum of all invoice components"
  }

  dimension: invoice_component_amount {
    type: number
    sql: ${TABLE}.invoice_component_amount ;;
    description: "Invoice component amount. For TOTAL, it is the invoice amount"
  }

  dimension: g2n_amount {
    type: number
    sql: ${TABLE}.g2n_amount ;;
    description: "The amount employer should be invoices for a specific cycle"
  }

  dimension: diff_invoice_g2n {
    type: number
    sql: ${TABLE}.diff_invoice_g2n ;;
    description: "Difference between the invoice component and g2n component, in local currency"
  }

  dimension: diff_invoice_g2n_usd {
    type: number
    sql: ${TABLE}.diff_invoice_g2n_usd ;;
    description: "Difference between the invoice component and g2n component, in USD"
  }

  dimension: reconciliation_status {
    type: string
    sql: ${TABLE}.reconciliation_status ;;
    description: "Status of the difference between invoice component and g2n component.
    'invoiced_correctly' means that the invoice is at the same value as the g2n,
    'over_invoiced' for invoices with a value higher than the G2N and
    'under_invoiced' for invoices with a value lower than the G2N"
  }

  dimension: payroll_legal_entity_country_code {
    type: string
    sql: ${TABLE}.payroll_legal_entity_country_code ;;
    description: "Country, in alpha 2 format, of the entity running the payroll"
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
    value_format_name: decimal_2
    sql: ${invoice_component_amount} ;;
    description: "Sum of invoice component amount"
  }

  measure: sum_g2n_amounts {
    type: sum
    value_format_name: decimal_2
    sql: ${g2n_amount} ;;
    description: "Sum of g2n component amount"
  }

  measure: sum_diff {
    type: sum
    value_format_name: decimal_2
    sql: ${diff_invoice_g2n} ;;
    description: "Sum of difference between invoice and g2n, in local currency"
  }

  measure: sum_diff_usd {
    type: sum
    value_format_name: decimal_2
    sql: ${diff_invoice_g2n_usd} ;;
    description: "Sum of difference between invoice and g2n, in USD"
  }

#}

}
