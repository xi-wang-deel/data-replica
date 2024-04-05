view: sorted_tax_service_billing {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_sorted_public.sorted_tax_service_billing
    -- if prod -- analytics.dbt_sorted_public.sorted_tax_service_billing
    ;;

  dimension: billing_country_code {
    type: string
    sql: ${TABLE}."BILLING_COUNTRY_CODE" ;;
  }

  dimension: business_id {
    type: string
    sql: ${TABLE}."BUSINESS_ID" ;;
  }

  dimension_group: created_at {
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

  dimension: custom_description {
    type: string
    sql: ${TABLE}."CUSTOM_DESCRIPTION" ;;
  }

  dimension: has_failed_attempt {
    type: yesno
    sql: ${TABLE}."HAS_FAILED_ATTEMPT" ;;
  }

  dimension: has_invoice_error {
    type: yesno
    sql: ${TABLE}."HAS_INVOICE_ERROR" ;;
  }

  dimension: has_notification_error {
    type: yesno
    sql: ${TABLE}."HAS_NOTIFICATION_ERROR" ;;
  }

  dimension: invoice_number {
    type: string
    sql: ${TABLE}."INVOICE_NUMBER" ;;
  }

  dimension_group: paid_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."PAYMENT_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: payment_intent_id {
    type: string
    sql: ${TABLE}."PAYMENT_INTENT_ID" ;;
  }

  dimension: platform_fee_net {
    type: number
    sql: ${TABLE}."PLATFORM_FEE_NET" ;;
  }

  dimension: platform_fee_net_currency {
    type: string
    sql: ${TABLE}."PLATFORM_FEE_NET_CURRENCY" ;;
  }

  dimension: platform_fee_total {
    type: number
    sql: ${TABLE}."PLATFORM_FEE_TOTAL" ;;
  }

  dimension: platform_fee_total_currency {
    type: string
    sql: ${TABLE}."PLATFORM_FEE_TOTAL_CURRENCY" ;;
  }

  dimension_group: price_set_on {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."PRICE_SET_ON_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: reason {
    type: string
    sql: ${TABLE}."REASON" ;;
  }

  dimension_group: service {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."SERVICE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: service_type {
    type: string
    sql: ${TABLE}."SERVICE_TYPE" ;;
  }

  dimension: state {
    type: string
    sql: ${TABLE}."STATE" ;;
  }

  dimension: tax_advisor_id {
    type: string
    sql: ${TABLE}."TAX_ADVISOR_ID" ;;
  }

  dimension: tax_advisory_id {
    type: string
    sql: ${TABLE}."TAX_ADVISORY_ID" ;;
  }

  dimension: tax_service_billing_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."TAX_SERVICE_BILLING_ID" ;;
  }

  dimension: ticket_id {
    type: number
    sql: ${TABLE}."TICKET_ID" ;;
  }

  dimension: total_net_amount {
    type: number
    sql: ${TABLE}."TOTAL_NET_AMOUNT" ;;
  }

  dimension: total_net_amount_currency {
    type: string
    sql: ${TABLE}."TOTAL_NET_AMOUNT_CURRENCY" ;;
  }

  dimension_group: updated {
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

  dimension: conversion_rate_platform_fee_total {
    type: number
    sql: ${TABLE}."CONVERSION_RATE_PLATFORM_FEE_TOTAL" ;;
  }

  dimension: platform_fee_total_usd {
    type: number
    sql: ${TABLE}."PLATFORM_FEE_TOTAL_USD" ;;
  }

  dimension: conversion_rate_platform_fee_net {
    type: number
    sql: ${TABLE}."CONVERSION_RATE_PLATFORM_FEE_NET" ;;
  }

  dimension: platform_fee_net_usd {
    type: number
    sql: ${TABLE}."PLATFORM_FEE_NET_USD" ;;
  }

  dimension: conversion_rate_total_net_amount {
    type: number
    sql: ${TABLE}."CONVERSION_RATE_TOTAL_NET_AMOUNT" ;;
  }

  dimension: total_net_amount_usd {
    type: number
    sql: ${TABLE}."TOTAL_NET_AMOUNT_USD" ;;
  }

##### MEASURES #####

  measure: count {
    label: "Count Distinct Tax Service Billings"
    type: count
    drill_fields: [tax_service_billing_id, state, total_net_amount, total_net_amount_currency, platform_fee_net, platform_fee_net_currency, platform_fee_total, platform_fee_total_currency]
  }

  measure: sum_platform_fee_total_usd {
    type: sum
    sql: ${platform_fee_total_usd} ;;
    value_format_name: usd
    drill_fields: [tax_service_billing_id, state, platform_fee_total, platform_fee_total_currency, conversion_rate_platform_fee_total, platform_fee_total_usd]
  }

  measure: sum_platform_fee_net_usd {
    type: sum
    sql: ${platform_fee_net_usd} ;;
    value_format_name: usd
    drill_fields: [tax_service_billing_id, state, platform_fee_net, platform_fee_net_currency, conversion_rate_platform_fee_net, platform_fee_net_usd]
  }

  measure: sum_total_net_amount_usd {
    type: sum
    sql: ${total_net_amount_usd} ;;
    value_format_name: usd
    drill_fields: [tax_service_billing_id, state, total_net_amount, total_net_amount_currency, conversion_rate_total_net_amount, total_net_amount_usd]
  }
}
