view: fact_payment_requests {
  sql_table_name: "DBT_PAYMENTS"."FACT_PAYMENT_REQUESTS"
    ;;

  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }

  dimension: amount_usd {
    type: number
    sql: ${TABLE}."AMOUNT_USD" ;;
  }

  dimension: beneficiary_details {
    type: string
    sql: ${TABLE}."BENEFICIARY_DETAILS" ;;
  }

  dimension: beneficiary_id {
    type: string
    sql: ${TABLE}."BENEFICIARY_ID" ;;
  }

  dimension: beneficiary_name {
    type: string
    sql: ${TABLE}."BENEFICIARY_NAME" ;;
  }

  dimension: beneficiary_profile_id {
    type: number
    sql: ${TABLE}."BENEFICIARY_PROFILE_ID" ;;
  }

  dimension: beneficiary_type {
    type: string
    sql: ${TABLE}."BENEFICIARY_TYPE" ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: debtor_provider {
    type: string
    sql: ${TABLE}."DEBTOR_PROVIDER" ;;
  }

  dimension: employment_country {
    type: string
    sql: ${TABLE}."EMPLOYMENT_COUNTRY" ;;
  }

  dimension: external_id {
    type: string
    sql: ${TABLE}."EXTERNAL_ID" ;;
  }

  dimension: initiated_via {
    type: string
    sql: ${TABLE}."INITIATED_VIA" ;;
  }

  dimension: is_ocp {
    type: yesno
    sql: ${TABLE}."IS_OCP" ;;
  }

  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}."LEGAL_ENTITY_ID" ;;
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_NAME" ;;
  }

  dimension: manual_psp {
    type: string
    sql: ${TABLE}."MANUAL_PSP" ;;
  }

  dimension_group: max_arrival {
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
    sql: ${TABLE}."MAX_ARRIVAL_TIME" ;;
  }

  dimension: package_name {
    type: string
    sql: ${TABLE}."PACKAGE_NAME" ;;
  }

  dimension: package_id {
    type: string
    sql: ${TABLE}."PAYOUT_PACKAGE_ID" ;;
  }

  dimension: payment_reference {
    type: string
    sql: ${TABLE}."PAYMENT_REFERENCE" ;;
  }

  dimension: payment_request_payload {
    type: string
    sql: ${TABLE}."PAYMENT_REQUEST_PAYLOAD" ;;
  }

  dimension_group: payroll_cycle_end {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."PAYROLL_CYCLE_END" ;;
  }

  dimension_group: payroll_cycle_start {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."PAYROLL_CYCLE_START" ;;
  }

  dimension: payroll_id {
    type: string
    sql: ${TABLE}."PAYROLL_ID" ;;
  }

  dimension: payroll_is_offcycle {
    type: yesno
    sql: ${TABLE}."PAYROLL_IS_OFFCYCLE" ;;
  }

  dimension: product {
    type: string
    sql: ${TABLE}."PRODUCT" ;;
  }

  dimension: psp_request_payload {
    type: string
    sql: ${TABLE}."PSP_REQUEST_PAYLOAD" ;;
  }

  dimension: psp_response_payload {
    type: string
    sql: ${TABLE}."PSP_RESPONSE_PAYLOAD" ;;
  }

  dimension: purpose_code {
    type: string
    sql: ${TABLE}."PURPOSE_CODE" ;;
  }

  dimension_group: request_initiated {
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
    sql: ${TABLE}."REQUEST_INITIATED_AT" ;;
  }

  dimension_group: request_created {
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
    sql: ${TABLE}."REQUEST_CREATED_AT" ;;
  }

  dimension_group: request_deleted {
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
    sql: ${TABLE}."REQUEST_DELETED_AT" ;;
  }

  dimension: request_id {
    type: number
    sql: ${TABLE}."REQUEST_ID" ;;
  }

  dimension_group: request_updated {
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
    sql: ${TABLE}."REQUEST_UPDATED_AT" ;;
  }

  dimension_group: request_canceled {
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
    sql: ${TABLE}."REQUEST_CANCELED_AT" ;;
  }

  dimension_group: request_failed {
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
    sql: ${TABLE}."REQUEST_FAILED_AT" ;;
  }

  dimension_group: request_approved {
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
    sql: ${TABLE}."REQUEST_APPROVED_AT" ;;
  }

  dimension_group: request_completed {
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
    sql: ${TABLE}."REQUEST_COMPLETED_AT" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  ##### MEASURES #####

  measure: count {
    type: count
    drill_fields: []
  }

  measure: count_request_ids {
    type: count_distinct
    sql: ${request_id}  ;;
  }

  measure: count_completed {
    type: count_distinct
    sql: case when ${status} = 'COMPLETED' then ${request_id} end  ;;
  }

  measure: count_failed_or_cancelled {
    type: count_distinct
    sql: case when ${status} in ('REQUEST_FAILED', 'FAILED', 'CANCELLED') then ${request_id} end  ;;
  }

  measure: count_distinct_country {
    type: count_distinct
    sql: ${employment_country}  ;;
  }

  measure: count_packages {
    type: count_distinct
    sql: ${package_id}  ;;
    description: "Distinct count of payout_package_id"
  }

  measure: amount_paid {
    type: sum
    sql: case when ${status} = 'COMPLETED' then ${amount} end ;;
    description: "Total amount paid (where status was completed)"
  }

  measure: amount_usd_paid {
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: case when ${status} = 'COMPLETED' then ${amount_usd} end ;;
    description: "Total amount paid in USD (where status was completed)"
  }

}
