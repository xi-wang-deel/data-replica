view: fact_transactions {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payments.fact_transactions
    -- if prod -- analytics.dbt_payments.fact_transactions
    ;;

############    DIMENSIONS        ##############

  dimension: transaction_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."TRANSACTION_ID" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: advance_id {
    type: number
    sql: ${TABLE}."ADVANCE_ID" ;;
  }

  dimension: item_id {
    hidden:  yes
    type: number
    sql: ${TABLE}."ITEM_ID" ;;
  }

  dimension: card_transaction_id {
    type: number
    sql: ${TABLE}."CARD_TRANSACTION_ID" ;;
  }

  dimension: repayment_id {
    type: number
    sql: ${TABLE}."REPAYMENT_ID" ;;
  }

  dimension: team_id {
    type: number
    sql: ${TABLE}."TEAM_ID" ;;
  }

  dimension: transaction_type {
    type: string
    sql: ${TABLE}."TRANSACTION_TYPE" ;;
  }

  dimension: is_pending {
    type: string
    sql: ${TABLE}."PENDING" ;;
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
    sql: ${TABLE}."CREATED_AT" ;;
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
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  dimension_group: completed {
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
    sql: ${TABLE}."COMPLETED_AT" ;;
  }

  dimension: amount_local_currency {
    type: number
    sql: ${TABLE}."AMOUNT_LOCAL_CURRENCY" ;;
  }

  dimension: transaction_currency {
    type: string
    sql: ${TABLE}."TRANSACTION_CURRENCY" ;;
  }

  dimension: currency_fx_rate {
    type: number
    sql: ${TABLE}."CURRENCY_FX_RATE" ;;
  }

  dimension: amount_usd {
    type: number
    sql: ${TABLE}."AMOUNT_USD" ;;
  }

  dimension: transaction_country {
    type: string
    sql: ${TABLE}."TRANSACTION_COUNTRY" ;;
  }

  dimension: used_psp {
    type: string
    sql: ${TABLE}."USED_PSP" ;;
  }

############    MEASURES        ##############

  measure: count {
    type: count
    drill_fields: []
  }

  measure: sum_pay_in_transactions_amount_local_currency {
    type: sum
    group_label: "Local Currency"
    value_format_name: currency_value_format
    filters: [transaction_type: "pay_in"]
    sql: ${amount_local_currency} ;;
    drill_fields: []
  }

  measure: sum_pay_out_transactions_amount_local_currency {
    type: sum
    group_label: "Local Currency"
    value_format_name: currency_value_format
    filters: [transaction_type: "pay_out"]
    sql: ${amount_local_currency} ;;
    drill_fields: []
  }

  measure: sum_transactions_amount_local_currency {
    type: number
    group_label: "Local Currency"
    value_format_name: currency_value_format
    sql: ${sum_pay_in_transactions_amount_local_currency} - ${sum_pay_out_transactions_amount_local_currency};;
    drill_fields: []
  }

  measure: sum_pay_in_transactions_amount_usd {
    type: sum
    group_label: "USD"
    value_format_name: currency_value_format
    filters: [transaction_type: "pay_in"]
    sql: ${amount_usd};;
    drill_fields: []
  }

  measure: sum_pay_out_transactions_amount_usd {
    type: sum
    group_label: "USD"
    value_format_name: currency_value_format
    filters: [transaction_type: "pay_out"]
    sql: ${amount_usd};;
    drill_fields: []
  }

  measure: sum_transactions_amount_usd {
    type: number
    group_label: "USD"
    value_format_name: currency_value_format
    sql: ${sum_pay_in_transactions_amount_usd} - ${sum_pay_out_transactions_amount_usd};;
    drill_fields: []
  }

  measure: count_distinct_profiles {
    type: count_distinct
    sql:  ${profile_id} ;;
  }

  measure: count_distinct_contracts {
    type: count_distinct
    sql:  ${contract_id} ;;
  }



############    CUSTOM MEASURES       ##############


}
