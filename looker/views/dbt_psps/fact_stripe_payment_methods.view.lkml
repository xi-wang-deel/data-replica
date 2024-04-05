view: fact_stripe_payment_methods {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_psps.fact_stripe_payment_methods
    -- if prod -- analytics.dbt_psps.fact_stripe_payment_methods
    ;;
  dimension: billing_detail_address_city {
    group_label: "Billing details"
    type: string
    sql: ${TABLE}."BILLING_DETAIL_ADDRESS_CITY" ;;
  }

  dimension: billing_detail_address_country {
    group_label: "Billing details"
    type: string
    sql: ${TABLE}."BILLING_DETAIL_ADDRESS_COUNTRY" ;;
  }

  dimension: billing_detail_address_line_1 {
    group_label: "Billing details"
    type: string
    sql: ${TABLE}."BILLING_DETAIL_ADDRESS_LINE_1" ;;
  }

  dimension: billing_detail_address_line_2 {
    group_label: "Billing details"
    type: string
    sql: ${TABLE}."BILLING_DETAIL_ADDRESS_LINE_2" ;;
  }

  dimension: billing_detail_address_postal_code {
    group_label: "Billing details"
    type: string
    sql: ${TABLE}."BILLING_DETAIL_ADDRESS_POSTAL_CODE" ;;
  }

  dimension: billing_detail_address_state {
    group_label: "Billing details"
    type: string
    sql: ${TABLE}."BILLING_DETAIL_ADDRESS_STATE" ;;
  }

  dimension: billing_detail_email {
    group_label: "Billing details"
    type: string
    sql: ${TABLE}."BILLING_DETAIL_EMAIL" ;;
  }

  dimension: billing_detail_name {
    group_label: "Billing details"
    type: string
    sql: ${TABLE}."BILLING_DETAIL_NAME" ;;
  }

  dimension: billing_detail_phone {
    group_label: "Billing details"
    type: string
    sql: ${TABLE}."BILLING_DETAIL_PHONE" ;;
  }

  dimension_group: created {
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

  dimension: is_livemode {
    type: yesno
    sql: ${TABLE}."IS_LIVEMODE" ;;
  }

  dimension: stripe_customer_id {
    group_label: "Foreign keys"
    type: string
    sql: ${TABLE}."STRIPE_CUSTOMER_ID" ;;
  }

  dimension: stripe_payment_method_id {
    type: string
    sql: ${TABLE}."STRIPE_PAYMENT_METHOD_ID" ;;
    primary_key: yes
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  ##############
  #---DETAIL---#
  ##############

  set: detail {
    fields: [
      stripe_payment_method_id,
      created_time,
      type
    ]
  }

  ################
  #---MEASURES---#
  ################

  measure: count {
    type: count
    drill_fields: [detail*]
  }
}
