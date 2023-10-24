view: fact_paygroup_invoices {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_PAYGROUP_INVOICES" ;;

  ##################
  #---VIEW ADMIN---#
  ##################

  ## Owner: Bohdan Karasov, Fintech
  ## Created date: 2023-09-28
  ## Updated date: 2023-10-23
  ## Description: Paygroup migrated their invoices from Xero to Deel. As a crucial step in this transition, each invoice generated through Deel must be imported into Xero to generate a tax report. This model helps to streamline this shift in Paygroup's invoicing process to Deel. There is no primary key.


  ############
  #---SETS---#
  ############

  #{
    set: detail {
      fields: [
        bill_to_legal_entity_name,
        bill_from_legal_entity_name,
        description,
        service_report_type,
        tax_type,
        service_period
      ]
    }
  #}

  ##################
  #---DIMENSIONS---#
  ##################

  #{

  dimension: net_amount {
    type: number
    sql: ${TABLE}."NET_AMOUNT" ;;
    description: "Line item net amount w/o tax"
    value_format_name: decimal_2
  }
  dimension: invoice_tax_amount {
    type: number
    sql: ${TABLE}."INVOICE_TAX_AMOUNT" ;;
    description: "Total amount of tax per invoice"
    value_format_name: decimal_2
  }
  dimension: service_item_tax_amount {
    type: number
    sql: ${TABLE}."SERVICE_ITEM_TAX_AMOUNT" ;;
    description: "Manually calculated service item amount of tax per invoice"
    value_format_name: decimal_2
  }
  dimension: tax_rate {
    type: number
    sql: ${TABLE}."TAX_RATE" ;;
    description: "Manually calculated tax rate"
    value_format_name: percent_2
  }
  dimension: is_sum_of_line_items_tax_equals_total_tax {
    type: yesno
    sql: ${TABLE}."IS_SUM_OF_LINE_ITEMS_TAX_EQUALS_TOTAL_TAX" ;;
    description: "Check for service item tax calculation. True if the sum of taxes of separate service items equals to total invoice tax amount"
  }
  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
    description: "Invoice currency"
  }
  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
    description: "Description from service reports"
  }
  dimension_group: due {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."DUE_DATE" AS TIMESTAMP_NTZ) ;;
    description: "Timestamp with due date after adding the payment term to invoice date"
  }
  dimension: invoice_id {
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
    description: "Interanl Deel invoice id"
  }
  dimension: invoice_number {
    type: string
    sql: ${TABLE}."INVOICE_NUMBER" ;;
    description: "Client invoice number"
  }
  dimension_group: issued {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."ISSUED_AT" AS TIMESTAMP_NTZ) ;;
    description: "Timestamp when invoice was issued"
  }
  dimension: bill_to_legal_entity_name {
    type: string
    sql: ${TABLE}."BILL_TO_LEGAL_ENTITY_NAME" ;;
    description: "The name of the invoice recipient legal entity"
  }
  dimension: bill_from_legal_entity_name {
    type: string
    sql: ${TABLE}."BILL_FROM_LEGAL_ENTITY_NAME" ;;
    description: "The name of the invoice sender legal entity"
  }
  dimension: invoice_status {
    type: string
    sql: ${TABLE}."INVOICE_STATUS" ;;
    description: "The current invoice status"
  }
  dimension: service_items_count {
    type: number
    sql: ${TABLE}."SERVICE_ITEMS_COUNT" ;;
    description: "Payslip number"
  }
  dimension: service_period {
    type: string
    sql: ${TABLE}."SERVICE_PERIOD" ;;
    description: "Month of service"
  }
  dimension: service_report_type {
    type: string
    sql: ${TABLE}."SERVICE_REPORT_TYPE" ;;
    description: "GL account code"
  }
  dimension: tax_type {
    type: string
    sql: ${TABLE}."TAX_TYPE" ;;
    description: "Type of tax"
  }

  #}

  #################
  #--- MEASURES ---#
  #################

  #{
  measure: count {
    type: count
    drill_fields: [detail*]
    description: "The number of records"
  }
  measure: sum_net_amount {
    type: sum
    sql: ${net_amount} ;;
    drill_fields: [detail*]
    description: "Net taxable amount before tax"
    value_format_name: decimal_2
  }
  measure: sum_tax_amount {
    type: sum
    sql: ${service_item_tax_amount} ;;
    drill_fields: [detail*]
    description: "Manually calculated tax amount"
    value_format_name: decimal_2
  }
  measure: sum_gross_amount {
    type: number
    sql: ${sum_tax_amount} + ${sum_net_amount} ;;
    drill_fields: [detail*]
    description: "Manually calculated net taxable amount before tax + tax amount"
    value_format_name: decimal_2
  }
  #}
}
