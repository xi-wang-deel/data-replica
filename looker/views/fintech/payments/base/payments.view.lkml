view: payments {
    sql_table_name:
        -- if dev -- dev_analytics.payments.fact_payments
        -- if prod -- analytics.payments.fact_payments
    ;;

  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }

  dimension: beneficiary_swift {
    type: string
    sql: ${TABLE}."BENEFICIARY_SWIFT" ;;
  }

  dimension: client_ref {
    type: string
    sql: ${TABLE}."TRANSACTION_ID" ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: error_message {
    type: string
    sql: ${TABLE}."ERROR_MESSAGE" ;;
  }

  dimension: fx_rate_currency {
    type: number
    sql: ${TABLE}."FX_RATE_CURRENCY" ;;
  }

  dimension: fx_rate_usd {
    type: number
    sql: ${TABLE}."FX_RATE_USD" ;;
  }

  dimension: intermediary_swift {
    type: string
    sql: ${TABLE}."INTERMEDIARY_SWIFT" ;;
  }

  dimension: is_error {
    type: number
    sql: ${TABLE}."IS_ERROR" ;;
  }

  dimension: payment_id {
    type: number
    sql: ${TABLE}."PAYMENT_ID" ;;
    primary_key: yes
  }

  dimension: payment_request_id {
    type: number
    description: "ID of the related payment request"
    sql: ${TABLE}."PAYMENT_REQUEST_ID" ;;
  }

  dimension: provider {
    type: string
    sql: ${TABLE}."PROVIDER" ;;
  }

  dimension: provider_ref {
    type: string
    sql: ${TABLE}."PROVIDER_REF" ;;
  }

  dimension: legal_type {
    type: string
    description: "Uses saved withdrawal method settings: PRIVATE - withdrawals to own account, BUSINESS - to someone else’s account"
    sql: ${TABLE}."LEGAL_TYPE" ;;
  }

  dimension: settlement_amount {
    type: number
    sql: ${TABLE}."SETTLEMENT_AMOUNT" ;;
  }

  dimension: settlement_currency {
    type: string
    sql: ${TABLE}."SETTLEMENT_CURRENCY" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: to_currency {
    type: string
    sql: ${TABLE}."TO_CURRENCY" ;;
  }

  dimension: to_currency_amount {
    type: number
    sql: ${TABLE}."TO_CURRENCY_AMOUNT" ;;
  }

  dimension: has_retry_new_method  {
    type: yesno
    description: "Flags if the payment retry, within the same payment request, has a new payment method (different method uuid)"
    sql: ${TABLE}."HAS_RETRY_NEW_METHOD" ;;
  }

  dimension: is_successful_retry  {
    type: yesno
    description: "Flags if a payment is a successful retry within a payment request -> this means status of the payment is SUCCESSFUL, while the status of the previoys payment was RETRIED"
    sql: ${TABLE}."IS_SUCCESSFUL_RETRY" ;;
  }

  dimension: is_successful_retry_new_bank_details  {
    type: yesno
    description: "Flags if the retry, within the same payment request, is successful. We consider the bank details to be new if the method used for the successful retry is different to the previous retried payment"
    sql: ${TABLE}."IS_SUCCESSFUL_RETRY_NEW_BANK_DETAILS" ;;
  }

  dimension_group: first_succeeded {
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
    sql: CAST(${TABLE}."FIRST_SUCCEEDED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_failed {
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
    sql: CAST(${TABLE}."FIRST_FAILED_AT" AS TIMESTAMP_NTZ) ;;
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

  dimension_group: last_eta {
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
    sql: ${TABLE}."LAST_ETA_AT" ;;
  }

  dimension_group: first_eta {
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
    sql: ${TABLE}."FIRST_ETA_AT" ;;
  }

  dimension_group: last_succeeded {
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
    sql: ${TABLE}."LAST_SUCCEEDED_AT" ;;
  }

  dimension_group: time_to_succeed {
    type: duration
    intervals: [minute, hour, day, week, month, year]
    sql_start: ${TABLE}."FIRST_ETA_AT" ;;
    sql_end: ${TABLE}."LAST_SUCCEEDED_AT" ;;
  }

  dimension_group: time_to_process {
    type: duration
    intervals: [minute, hour, day, week, month, year]
    sql_start: ${TABLE}."CREATED_AT" ;;
    sql_end: ${TABLE}."LAST_SUCCEEDED_AT" ;;
  }

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_created {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${created_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${created_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${created_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${created_quarter}
    END ;;
  }

  ####### MEASURES ##########

  measure: count {
    type: count
    drill_fields: [client_ref, currency, amount]
  }

  measure: count_failed_payments {
    type: sum
    sql: case
          when ${status} = 'FAILED' then 1
          else 0
        end;;
    drill_fields: [client_ref, currency, amount]
  }

  measure: failed_payments_rate {
    type: number
    value_format: "0.00%"
    sql: ${count_failed_payments}* 1.0 /NULLIF(${count},0) ;;
  }

  measure: sum_amount {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${amount};;
  }

  measure: sum_settlement_amount {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${settlement_amount};;
  }

  measure: avg_minutes_to_process {
    group_label: "Processing Time"
    type:  average
    precision: 2
    sql: timestampdiff('minute', ${created_time}, least(coalesce(${first_succeeded_time}, ${first_failed_time})) ) ;;
  }

  measure: median_minutes_to_process {
    group_label: "Processing Time"
    type:  median
    precision: 2
    sql: timestampdiff('minute', ${created_time}, least(coalesce(${first_succeeded_time}, ${first_failed_time})) ) ;;
  }

  measure: avg_minutes_to_succeeded {
    group_label: "Processing Time"
    type:  average
    precision: 2
    sql: timestampdiff('minute', ${created_time}, ${first_succeeded_time} ) ;;
  }

  measure: median_minutes_to_succeeded {
    group_label: "Processing Time"
    type:  median
    precision: 2
    sql: timestampdiff('minute', ${created_time}, ${first_succeeded_time} ) ;;
  }

  measure: avg_minutes_to_failed {
    group_label: "Processing Time"
    type:  average
    precision: 2
    sql: timestampdiff('minute', ${created_time}, ${first_failed_time} ) ;;
  }

  measure: median_minutes_to_failed {
    group_label: "Processing Time"
    type:  median
    precision: 2
    sql: timestampdiff('minute', ${created_time}, ${first_failed_time} ) ;;
  }
}
