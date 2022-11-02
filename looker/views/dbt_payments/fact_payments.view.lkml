view: fact_payments {
  sql_table_name: "DBT_PAYMENTS"."FACT_PAYMENTS"
    ;;

  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }

  dimension: bank_data_currency {
    type: string
    sql: ${TABLE}."BANK_DATA_CURRENCY" ;;
  }

  dimension: beneficiary_swift {
    type: string
    sql: ${TABLE}."BENEFICIARY_SWIFT" ;;
  }

  dimension: client_ref {
    type: string
    sql: ${TABLE}."TRANSACTION_ID" ;;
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

  dimension: data {
    type: string
    sql: ${TABLE}."DATA" ;;
  }

  dimension_group: deleted {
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
    sql: CAST(${TABLE}."DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: error_message {
    type: string
    sql: ${TABLE}."ERROR_MESSAGE" ;;
  }

  dimension: fees {
    type: string
    sql: ${TABLE}."FEES" ;;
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

  dimension: result {
    type: string
    sql: ${TABLE}."RESULT" ;;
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
}
