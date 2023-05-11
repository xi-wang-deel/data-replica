view: sorted_expenses {
  sql_table_name: "DBT_SORTED_PUBLIC"."SORTED_EXPENSES"
    ;;

  dimension: business_id {
    description: "ID of the business entity created by the contractor"
    type: string
    sql: ${TABLE}."BUSINESS_ID" ;;
  }

  dimension: category {
    description: "Category of the expense"
    type: string
    sql: ${TABLE}."CATEGORY" ;;
  }

  dimension: conversion_rate_total_amount {
    description: "Conversion rate used to convert total amount in USD"
    type: number
    sql: ${TABLE}."CONVERSION_RATE_TOTAL_AMOUNT" ;;
  }

  dimension_group: created {
    description: "Date of creation of the expense"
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: currency {
    description: "Currency of the expense"
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: description {
    description: "Description of the expense"
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension_group: expense {
    description: "Date of when the expense was performed"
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
    sql: CAST(${TABLE}."EXPENSE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: expense_id {
    primary_key: yes
    description: "ID of the expense"
    type: string
    sql: ${TABLE}."EXPENSE_ID" ;;
  }

  dimension: recurring_activity_id {
    description: "Foreign key linking the expense to the corresponding recurring activity, if it is recurring"
    type: string
    sql: ${TABLE}."RECURRING_ACTIVITY_ID" ;;
  }

  dimension: supplier_country_code {
    description: "Country code of the supplier"
    type: string
    sql: ${TABLE}."SUPPLIER_COUNTRY_CODE" ;;
  }

  dimension: total_amount {
    description: "Total amount of the expense in local currency"
    type: number
    sql: ${TABLE}."TOTAL_AMOUNT" ;;
  }

  dimension: total_amount_usd {
    description: "Total amount of the expense in USD"
    type: number
    sql: ${TABLE}."TOTAL_AMOUNT_USD" ;;
  }

  dimension_group: updated {
    description: "Date of last update of the expense"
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: vat {
    description: "VAT of the expense"
    type: string
    sql: ${TABLE}."VAT" ;;
  }

  measure: count {
    label: "Count Distinct Expenses"
    type: count
    drill_fields: [expense_id, category, expense_raw, total_amount_usd]
  }
}
