view: fact_stripe_charges {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_psps.fact_stripe_charges
    -- if prod -- analytics.dbt_psps.fact_stripe_charges
    ;;

  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }

  dimension: amount_refunded {
    type: number
    sql: ${TABLE}."AMOUNT_REFUNDED" ;;
  }

  dimension: application {
    type: string
    sql: ${TABLE}."APPLICATION" ;;
  }

  dimension: application_fee_amount {
    type: number
    sql: ${TABLE}."APPLICATION_FEE_AMOUNT" ;;
  }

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

  dimension: calculated_statement_descriptor {
    type: string
    sql: ${TABLE}."CALCULATED_STATEMENT_DESCRIPTOR" ;;
  }

  dimension: connected_account_id {
    type: string
    sql: ${TABLE}."CONNECTED_ACCOUNT_ID" ;;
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

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: destination {
    type: string
    sql: ${TABLE}."DESTINATION" ;;
  }

  dimension: failure_code {
    type: string
    sql: ${TABLE}."FAILURE_CODE" ;;
  }

  dimension: failure_message {
    type: string
    sql: ${TABLE}."FAILURE_MESSAGE" ;;
  }

  dimension: fraud_details_stripe_report {
    type: string
    sql: ${TABLE}."FRAUD_DETAILS_STRIPE_REPORT" ;;
  }

  dimension: fraud_details_user_report {
    type: string
    sql: ${TABLE}."FRAUD_DETAILS_USER_REPORT" ;;
  }

  dimension: is_captured {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}."IS_CAPTURED" ;;
  }

  dimension: is_livemode {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}."IS_LIVEMODE" ;;
  }

  dimension: is_paid {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}."IS_PAID" ;;
  }

  dimension: is_refunded {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}."IS_REFUNDED" ;;
  }

  dimension: invoice_id {
    type: string
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: on_behalf_of {
    type: string
    sql: ${TABLE}."ON_BEHALF_OF" ;;
  }

  dimension: outcome_network_status {
    group_label: "Outcome"
    type: string
    sql: ${TABLE}."OUTCOME_NETWORK_STATUS" ;;
  }

  dimension: outcome_reason {
    group_label: "Outcome"
    type: string
    sql: ${TABLE}."OUTCOME_REASON" ;;
  }

  dimension: outcome_risk_level {
    group_label: "Outcome"
    type: string
    sql: ${TABLE}."OUTCOME_RISK_LEVEL" ;;
  }

  dimension: outcome_risk_score {
    group_label: "Outcome"
    type: number
    sql: ${TABLE}."OUTCOME_RISK_SCORE" ;;
  }

  dimension: outcome_seller_message {
    group_label: "Outcome"
    type: string
    sql: ${TABLE}."OUTCOME_SELLER_MESSAGE" ;;
  }

  dimension: outcome_type {
    group_label: "Outcome"
    type: string
    sql: ${TABLE}."OUTCOME_TYPE" ;;
  }

  dimension: receipt_email {
    type: string
    sql: ${TABLE}."RECEIPT_EMAIL" ;;
  }

  dimension: receipt_number {
    type: string
    sql: ${TABLE}."RECEIPT_NUMBER" ;;
  }

  dimension: receipt_url {
    type: string
    sql: ${TABLE}."RECEIPT_URL" ;;
  }

  dimension: shipping_address_city {
    group_label: "Shipping"
    type: string
    sql: ${TABLE}."SHIPPING_ADDRESS_CITY" ;;
  }

  dimension: shipping_address_country {
    group_label: "Shipping"
    type: string
    sql: ${TABLE}."SHIPPING_ADDRESS_COUNTRY" ;;
  }

  dimension: shipping_address_line_1 {
    group_label: "Shipping"
    type: string
    sql: ${TABLE}."SHIPPING_ADDRESS_LINE_1" ;;
  }

  dimension: shipping_address_line_2 {
    group_label: "Shipping"
    type: string
    sql: ${TABLE}."SHIPPING_ADDRESS_LINE_2" ;;
  }

  dimension: shipping_address_postal_code {
    group_label: "Shipping"
    type: string
    sql: ${TABLE}."SHIPPING_ADDRESS_POSTAL_CODE" ;;
  }

  dimension: shipping_address_state {
    group_label: "Shipping"
    type: string
    sql: ${TABLE}."SHIPPING_ADDRESS_STATE" ;;
  }

  dimension: shipping_carrier {
    group_label: "Shipping"
    type: string
    sql: ${TABLE}."SHIPPING_CARRIER" ;;
  }

  dimension: shipping_name {
    group_label: "Shipping"
    type: string
    sql: ${TABLE}."SHIPPING_NAME" ;;
  }

  dimension: shipping_phone {
    group_label: "Shipping"
    type: string
    sql: ${TABLE}."SHIPPING_PHONE" ;;
  }

  dimension: shipping_tracking_number {
    group_label: "Shipping"
    type: string
    sql: ${TABLE}."SHIPPING_TRACKING_NUMBER" ;;
  }

  dimension: source_transfer {
    type: string
    sql: ${TABLE}."SOURCE_TRANSFER" ;;
  }

  dimension: statement_descriptor {
    type: string
    sql: ${TABLE}."STATEMENT_DESCRIPTOR" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: stripe_balance_transaction_id {
    group_label: "Foreign keys"
    type: string
    sql: ${TABLE}."STRIPE_BALANCE_TRANSACTION_ID" ;;
  }

  dimension: stripe_bank_account_id {
    group_label: "Foreign keys"
    type: string
    sql: ${TABLE}."STRIPE_BANK_ACCOUNT_ID" ;;
  }

  dimension: stripe_card_id {
    group_label: "Foreign keys"
    type: string
    sql: ${TABLE}."STRIPE_CARD_ID" ;;
  }

  dimension: stripe_charge_id {
    type: string
    sql: ${TABLE}."STRIPE_CHARGE_ID" ;;
    primary_key: yes
  }

  dimension: stripe_customer_id {
    group_label: "Foreign keys"
    type: string
    sql: ${TABLE}."STRIPE_CUSTOMER_ID" ;;
  }

  dimension: stripe_invoice_id {
    group_label: "Foreign keys"
    type: string
    sql: ${TABLE}."STRIPE_INVOICE_ID" ;;
  }

  dimension: stripe_payment_intent_id {
    group_label: "Foreign keys"
    type: string
    sql: ${TABLE}."STRIPE_PAYMENT_INTENT_ID" ;;
  }

  dimension: stripe_payment_method_id {
    group_label: "Foreign keys"
    type: string
    sql: ${TABLE}."STRIPE_PAYMENT_METHOD_ID" ;;
  }

  dimension: stripe_source_id {
    group_label: "Foreign keys"
    type: string
    sql: ${TABLE}."STRIPE_SOURCE_ID" ;;
  }

  dimension: stripe_transfer_id {
    group_label: "Foreign keys"
    type: string
    sql: ${TABLE}."STRIPE_TRANSFER_ID" ;;
  }

  dimension: transfer_data_destination {
    type: string
    sql: ${TABLE}."TRANSFER_DATA_DESTINATION" ;;
  }

  dimension: transfer_group {
    type: string
    sql: ${TABLE}."TRANSFER_GROUP" ;;
  }

  ##############
  #---DETAIL---#
  ##############

  set: detail {
    fields: [
      stripe_charge_id,
      created_time,
      currency,
      amount,
      amount_refunded,
      status,
      failure_code,
      failure_message
    ]
  }

  #########################
  #---CUSTOM DIMENSIONS---#
  #########################

  dimension: dispute_status {
    type: string
    sql: case when ${stripe_disputes.status} = 'lost' then ${stripe_disputes.status} else ${status} end ;;
  }

  ################
  #---MEASURES---#
  ################

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: sum_amount {
    type: sum
    sql: ${amount} ;;
    drill_fields: [detail*]
  }

}
