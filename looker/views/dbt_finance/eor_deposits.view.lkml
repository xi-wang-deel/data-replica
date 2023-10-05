view: eor_deposits {
  sql_table_name: "DBT_FINANCE"."EOR_DEPOSITS" ;;

##################
#---PARAMETERS---#
##################

#{
  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }
#}

############
#---SETS---#
############

#{
  set: detail {
    fields: [
      amount,
      amount_usd,
      category,
      contract_id,
      currency,
      deposit_name,
      deposit_type,
      invoice_id,
      is_paired_tms_transaction,
      issued_date,
      paid_date,
      transaction_id
    ]
  }
#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: amount {
    type: number
    description: "Deposit/Refund Amount in local currency"
    sql: ${TABLE}."AMOUNT" ;;
  }
  dimension: amount_usd {
    type: number
    description: "Deposit/Refund Amount in local currency"
    sql: ${TABLE}."AMOUNT_USD" ;;
  }
  dimension: category {
    type: string
    description: "Categories: deposit or refund"
    sql: ${TABLE}."CATEGORY" ;;
  }
  dimension: contract_id {
    type: number
    group_label: "IDs"
    description: "Technical ID representing contract ID (numerical value) from fact_contracts table"
    sql: ${TABLE}."CONTRACT_ID" ;;
  }
  dimension: currency {
    type: string
    description: "Contract currency. Currency in which employee or contractor gets paid."
    sql: ${TABLE}."CURRENCY" ;;
  }
  dimension: deposit_name {
    type: string
    description: "accrual_deposit, standard_deposits, accrual_and_severance_deposit_refunds, shield_deposits, shield_deposit_refunds, standard_deposit_refunds, severance_deposits, expected_standard_deposits"
    sql: ${TABLE}."DEPOSIT_NAME" ;;
  }
  dimension: deposit_type {
    type: string
    description: "Shield or eor"
    sql: ${TABLE}."DEPOSIT_TYPE" ;;
  }
  dimension: invoice_id {
    type: number
    group_label: "IDs"
    description: "Technical ID representing invoice ID (numerical value) from fact_invoices table"
    sql: ${TABLE}."INVOICE_ID" ;;
  }
  dimension: is_paired_tms_transaction {
    type: yesno
    description: "Boolean to check if the payment could be paired with 1 or many TMS transactions"
    sql: ${TABLE}."IS_PAIRED_TMS_TRANSACTION" ;;
  }
  dimension_group: issued {
    type: time
    description: "Invoice Issued at date"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."ISSUED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: paid {
    type: time
    description: "Invoice paid at date"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."PAID_AT" ;;
  }
  dimension: parent_invoice_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}."PARENT_INVOICE_ID" ;;
  }
  dimension: transaction_id {
    type: number
    group_label: "IDs"
    description: "Technical ID representing transaction ID (numerical value) from fact_transactions table"
    sql: ${TABLE}."TRANSACTION_ID" ;;
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: dynamic_timeframe_issued {
    group_label: "Dynamic timeframes"
    type: string
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' then ${issued_date}
        when {% parameter timeframe_picker %} = 'Week' then ${issued_week}
        when {% parameter timeframe_picker %} = 'Month' then ${issued_month}
        when {% parameter timeframe_picker %} = 'Quarter' then ${issued_quarter}
      end ;;
    description: "Invoice Issued at date"
  }
  dimension: dynamic_timeframe_paid {
    group_label: "Dynamic timeframes"
    type: string
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' then ${paid_date}
        when {% parameter timeframe_picker %} = 'Week' then ${paid_week}
        when {% parameter timeframe_picker %} = 'Month' then ${paid_month}
        when {% parameter timeframe_picker %} = 'Quarter' then ${paid_quarter}
      end ;;
    description: "Invoice paid at date"
  }
#}

#################
#--- MEASURES ---#
#################

#{
  measure: count {
    type: count
    drill_fields: [detail*]
  }
  measure: sum_amount {
    type: sum
    description: "sum of amount local currency"
    sql: ${amount} ;;
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }
  measure: sum_amount_usd {
    type: sum
    description: "sum of amount_usd"
    sql: ${amount_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
  }
  measure: count_invoices {
    type: count_distinct
    group_label: "Count of IDs"
    description: "sum of invoice_id"
    sql: ${invoice_id} ;;
    drill_fields: [detail*]
  }
  measure: count_transactions {
    type: count_distinct
    group_label: "Count of IDs"
    description: "sum of transaction_id"
    sql: ${transaction_id} ;;
    drill_fields: [detail*]
  }
  measure: count_contracts {
    type: count_distinct
    group_label: "Count of IDs"
    description: "sum of contract_id"
    sql: ${contract_id} ;;
    drill_fields: [detail*]
  }
  measure: sum_deposits_usd {
    type: sum
    filters: [category: "deposit"]
    description: ""
    sql: ${amount_usd} ;;
    drill_fields: [detail*]
  }
  measure: sum_refund_usd {
    type: sum
    filters: [category: "refund"]
    description: ""
    sql: ${amount_usd} ;;
    drill_fields: [detail*]
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################
#{
#}

}
