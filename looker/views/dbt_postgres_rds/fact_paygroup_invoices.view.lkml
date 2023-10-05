view: fact_paygroup_invoices {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_PAYGROUP_INVOICES" ;;

  ##################
  #---VIEW ADMIN---#
  ##################

  ## Owner: Bohdan Karasov, Fintech
  ## Created date: 2023-09-28
  ## Updated date: 2023-09-28
  ## Description: Paygroup migrated their invoices from Xero to Deel. As a crucial step in this transition, each invoice generated through Deel must be imported into Xero to generate a tax report. This model helps to streamline this shift in Paygroup's invoicing process to Deel. There is no primary key.


  ############
  #---SETS---#
  ############

  #{
    set: detail {
      fields: [
        legal_entity_name,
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
  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
    description: "Line item amount"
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
  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_NAME" ;;
    description: "The name of the legal entity"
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
  measure: sum_amount {
    type: sum
    sql: ${amount} ;;
    drill_fields: [detail*]
    description: "The amount of money"
  }
  #}
}
