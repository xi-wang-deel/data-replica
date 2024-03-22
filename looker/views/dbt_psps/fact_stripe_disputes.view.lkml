view: fact_stripe_disputes {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_psps.fact_stripe_disputes
    -- if prod -- analytics.dbt_psps.fact_stripe_disputes
    ;;

  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }

  dimension: balance_transaction {
    type: string
    sql: ${TABLE}."BALANCE_TRANSACTION" ;;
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

  dimension: evidence_access_activity_log {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_ACCESS_ACTIVITY_LOG" ;;
  }

  dimension: evidence_billing_address {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_BILLING_ADDRESS" ;;
  }

  dimension: evidence_cancellation_policy {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_CANCELLATION_POLICY" ;;
  }

  dimension: evidence_cancellation_policy_disclosure {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_CANCELLATION_POLICY_DISCLOSURE" ;;
  }

  dimension: evidence_cancellation_rebuttal {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_CANCELLATION_REBUTTAL" ;;
  }

  dimension: evidence_customer_communication {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_CUSTOMER_COMMUNICATION" ;;
  }

  dimension: evidence_customer_email_address {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_CUSTOMER_EMAIL_ADDRESS" ;;
  }

  dimension: evidence_customer_name {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_CUSTOMER_NAME" ;;
  }

  dimension: evidence_customer_purchase_ip {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_CUSTOMER_PURCHASE_IP" ;;
  }

  dimension: evidence_customer_signature {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_CUSTOMER_SIGNATURE" ;;
  }

  dimension_group: evidence_details_due_by {
    group_label: "Evidence"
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
    sql: CAST(${TABLE}."EVIDENCE_DETAILS_DUE_BY" AS TIMESTAMP_NTZ) ;;
  }

  dimension: evidence_details_has_evidence {
    group_label: "Evidence"
    type: yesno
    sql: ${TABLE}."EVIDENCE_DETAILS_HAS_EVIDENCE" ;;
  }

  dimension: evidence_details_past_due {
    group_label: "Evidence"
    type: yesno
    sql: ${TABLE}."EVIDENCE_DETAILS_PAST_DUE" ;;
  }

  dimension: evidence_details_submission_count {
    group_label: "Evidence"
    type: number
    sql: ${TABLE}."EVIDENCE_DETAILS_SUBMISSION_COUNT" ;;
  }

  dimension: evidence_duplicate_charge_documentation {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_DUPLICATE_CHARGE_DOCUMENTATION" ;;
  }

  dimension: evidence_duplicate_charge_explanation {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_DUPLICATE_CHARGE_EXPLANATION" ;;
  }

  dimension: evidence_duplicate_charge_id {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_DUPLICATE_CHARGE_ID" ;;
  }

  dimension: evidence_product_description {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_PRODUCT_DESCRIPTION" ;;
  }

  dimension: evidence_receipt {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_RECEIPT" ;;
  }

  dimension: evidence_refund_policy {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_REFUND_POLICY" ;;
  }

  dimension: evidence_refund_policy_disclosure {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_REFUND_POLICY_DISCLOSURE" ;;
  }

  dimension: evidence_refund_refusal_explanation {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_REFUND_REFUSAL_EXPLANATION" ;;
  }

  dimension: evidence_service_date {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_SERVICE_DATE" ;;
  }

  dimension: evidence_service_documentation {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_SERVICE_DOCUMENTATION" ;;
  }

  dimension: evidence_shipping_address {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_SHIPPING_ADDRESS" ;;
  }

  dimension: evidence_shipping_carrier {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_SHIPPING_CARRIER" ;;
  }

  dimension: evidence_shipping_date {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_SHIPPING_DATE" ;;
  }

  dimension: evidence_shipping_documentation {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_SHIPPING_DOCUMENTATION" ;;
  }

  dimension: evidence_shipping_tracking_number {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_SHIPPING_TRACKING_NUMBER" ;;
  }

  dimension: evidence_uncategorized_file {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_UNCATEGORIZED_FILE" ;;
  }

  dimension: evidence_uncategorized_text {
    group_label: "Evidence"
    type: string
    sql: ${TABLE}."EVIDENCE_UNCATEGORIZED_TEXT" ;;
  }

  dimension: is_charge_refundable {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}."IS_CHARGE_REFUNDABLE" ;;
  }

  dimension: is_livemode {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}."IS_LIVEMODE" ;;
  }

  dimension: reason {
    type: string
    sql: ${TABLE}."REASON" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: stripe_charge_id {
    type: string
    sql: ${TABLE}."STRIPE_CHARGE_ID" ;;
  }

  dimension: stripe_dispute_id {
    type: string
    sql: ${TABLE}."STRIPE_DISPUTE_ID" ;;
    primary_key: yes
  }

  ##############
  #---DETAIL---#
  ##############

  set: detail {
    fields: [
      stripe_dispute_id,
      created_time,
      currency,
      amount,
      status,
      reason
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
