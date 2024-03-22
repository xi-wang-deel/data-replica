view: deposits {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_eor.master_eor_deposits
    -- if prod -- analytics.dbt_eor.master_eor_deposits
    ;;

  dimension: accrual_and_severance_deposit_refund_amount {
    type: number
    group_label: "Accrual and severance deposits"
    sql: ${TABLE}."ACCRUAL_AND_SEVERANCE_DEPOSIT_REFUND_AMOUNT" ;;
    value_format_name: decimal_2
  }

  dimension: accrual_and_severance_deposit_refund_amount_usd {
    type: number
    group_label: "Accrual and severance deposits"
    sql: ${TABLE}."ACCRUAL_AND_SEVERANCE_DEPOSIT_REFUND_AMOUNT_USD" ;;
    value_format_name: negative_currency_value_format
  }

  dimension: accrual_and_severance_deposit_refund_currency {
    type: string
    group_label: "Accrual and severance deposits"
    sql: ${TABLE}."ACCRUAL_AND_SEVERANCE_DEPOSIT_REFUND_CURRENCY" ;;
  }

  dimension_group: accrual_and_severance_deposit_refund_invoice_issued {
    type: time
    group_label: "Accrual and severance deposits"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."ACCRUAL_AND_SEVERANCE_DEPOSIT_REFUND_INVOICE_ISSUED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: accrual_and_severance_deposit_refund_invoice_paid {
    type: time
    group_label: "Accrual and severance deposits"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."ACCRUAL_AND_SEVERANCE_DEPOSIT_REFUND_INVOICE_PAID_AT" ;;
  }

  dimension: accrual_deposit_amount {
    type: number
    group_label: "Accrual and severance deposits"
    sql: ${TABLE}."ACCRUAL_DEPOSIT_AMOUNT" ;;
    value_format_name: decimal_2
  }

  dimension: accrual_deposit_amount_usd {
    type: number
    group_label: "Accrual and severance deposits"
    sql: ${TABLE}."ACCRUAL_DEPOSIT_AMOUNT_USD" ;;
  }

  dimension_group: accrual_deposit_first_invoice_issued {
    type: time
    group_label: "Accrual and severance deposits"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."ACCRUAL_DEPOSIT_FIRST_INVOICE_ISSUED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: accrual_deposit_first_invoice_paid {
    type: time
    group_label: "Accrual and severance deposits"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."ACCRUAL_DEPOSIT_FIRST_INVOICE_PAID_AT" ;;
  }

  dimension: contract_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: count_accrual_and_severance_deposit_refund_invoices_paid {
    type: number
    group_label: "Accrual and severance deposits"
    value_format_name: id
    sql: ${TABLE}."COUNT_ACCRUAL_AND_SEVERANCE_DEPOSIT_REFUND_INVOICES_PAID" ;;
  }

  dimension: count_accrual_deposit_installments_paid {
    type: number
    group_label: "Accrual and severance deposits"
    value_format_name: id
    sql: ${TABLE}."COUNT_ACCRUAL_DEPOSIT_INSTALLMENTS_PAID" ;;
  }

  dimension: count_severance_deposit_installments_paid {
    type: number
    group_label: "Accrual and severance deposits"
    value_format_name: id
    sql: ${TABLE}."COUNT_SEVERANCE_DEPOSIT_INSTALLMENTS_PAID" ;;
  }

  dimension: count_shield_deposit_invoices_paid {
    type: number
    group_label: "Shield deposits"
    value_format_name: id
    sql: ${TABLE}."COUNT_SHIELD_DEPOSIT_INVOICES_PAID" ;;
  }

  dimension: count_standard_deposit_invoices_paid {
    type: number
    group_label: "Standard EOR deposits"
    value_format_name: id
    sql: ${TABLE}."COUNT_STANDARD_DEPOSIT_INVOICES_PAID" ;;
  }

  dimension: count_standard_deposit_refund_invoices_paid {
    type: number
    group_label: "Standard EOR deposits"
    value_format_name: id
    sql: ${TABLE}."COUNT_STANDARD_DEPOSIT_REFUND_INVOICES_PAID" ;;
  }

  dimension: contract_currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: deposit_type {
    type: string
    sql: ${TABLE}."DEPOSIT_TYPE" ;;
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: expected_standard_deposit_amount {
    type: number
    group_label: "Expected standard EOR deposits"
    sql: ${TABLE}."EXPECTED_STANDARD_DEPOSIT_AMOUNT" ;;
    value_format_name: decimal_2
  }

  dimension: expected_standard_deposit_amount_usd {
    type: number
    group_label: "Expected standard EOR deposits"
    sql: ${TABLE}."EXPECTED_STANDARD_DEPOSIT_AMOUNT_USD" ;;
    value_format_name: currency_value_format
  }

  dimension: expected_standard_deposit_currency {
    type: string
    group_label: "Expected standard EOR deposits"
    sql: ${TABLE}."EXPECTED_STANDARD_DEPOSIT_CURRENCY" ;;
  }

  dimension_group: expected_standard_deposit_invoice_issued {
    type: time
    group_label: "Expected standard EOR deposits"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."EXPECTED_STANDARD_DEPOSIT_INVOICE_ISSUED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: severance_deposit_amount {
    type: number
    group_label: "Accrual and severance deposits"
    sql: ${TABLE}."SEVERANCE_DEPOSIT_AMOUNT" ;;
    value_format_name: decimal_2
  }

  dimension: severance_deposit_amount_usd {
    type: number
    group_label: "Accrual and severance deposits"
    sql: ${TABLE}."SEVERANCE_DEPOSIT_AMOUNT_USD" ;;
    value_format_name: currency_value_format
  }

  dimension_group: severance_deposit_first_invoice_issued {
    type: time
    group_label: "Accrual and severance deposits"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."SEVERANCE_DEPOSIT_FIRST_INVOICE_ISSUED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: severance_deposit_first_invoice_paid {
    type: time
    group_label: "Accrual and severance deposits"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."SEVERANCE_DEPOSIT_FIRST_INVOICE_PAID_AT" ;;
  }

  dimension: shield_deposit_amount {
    type: number
    group_label: "Shield deposits"
    sql: coalesce(${TABLE}."SHIELD_DEPOSIT_AMOUNT", 0) ;;
    value_format_name: decimal_2
  }

  dimension: shield_deposit_amount_usd {
    type: number
    group_label: "Shield deposits"
    sql: ${TABLE}."SHIELD_DEPOSIT_AMOUNT_USD" ;;
    value_format_name: currency_value_format
  }

  dimension: shield_deposit_currency {
    type: string
    group_label: "Shield deposits"
    sql: ${TABLE}."SHIELD_DEPOSIT_CURRENCY" ;;
  }

  dimension_group: shield_deposit_first_invoice_issued {
    type: time
    group_label: "Shield deposits"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."SHIELD_DEPOSIT_FIRST_INVOICE_ISSUED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: shield_deposit_first_invoice_paid {
    type: time
    group_label: "Shield deposits"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."SHIELD_DEPOSIT_FIRST_INVOICE_PAID_AT" ;;
  }

  dimension: shield_deposit_net_position_amount_usd {
    type: number
    group_label: "Net positions [USD]"
    sql: ${TABLE}."SHIELD_DEPOSIT_NET_POSITION_AMOUNT_USD" ;;
    value_format_name: currency_value_format
  }

  dimension: shield_deposit_refund_amount {
    type: number
    group_label: "Shield deposits"
    sql: ${TABLE}."SHIELD_DEPOSIT_REFUND_AMOUNT" ;;
    value_format_name: decimal_2
  }

  dimension: shield_deposit_refund_amount_usd {
    type: number
    group_label: "Shield deposits"
    sql: ${TABLE}."SHIELD_DEPOSIT_REFUND_AMOUNT_USD" ;;
    value_format_name: negative_currency_value_format
  }

  dimension: shield_deposit_refund_currency {
    type: string
    group_label: "Shield deposits"
    sql: ${TABLE}."SHIELD_DEPOSIT_REFUND_CURRENCY" ;;
  }

  dimension: standard_deposit_amount {
    type: number
    group_label: "Standard EOR deposits"
    sql: ${TABLE}."STANDARD_DEPOSIT_AMOUNT" ;;
    value_format_name: decimal_2
  }

  dimension: standard_deposit_amount_usd {
    type: number
    group_label: "Standard EOR deposits"
    sql: ${TABLE}."STANDARD_DEPOSIT_AMOUNT_USD" ;;
    value_format_name: currency_value_format
  }

  dimension: standard_deposit_currency {
    type: string
    group_label: "Standard EOR deposits"
    sql: ${TABLE}."STANDARD_DEPOSIT_CURRENCY" ;;
  }

  dimension_group: standard_deposit_invoice_issued_at {
    type: time
    group_label: "Standard EOR deposits"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STANDARD_DEPOSIT_INVOICE_ISSUED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: standard_deposit_invoice_paid {
    type: time
    group_label: "Standard EOR deposits"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."STANDARD_DEPOSIT_INVOICE_PAID_AT" ;;
  }

  dimension: standard_deposit_net_position_amount_usd {
    type: number
    group_label: "Net positions [USD]"
    sql: ${TABLE}."STANDARD_DEPOSIT_NET_POSITION_AMOUNT_USD" ;;
    value_format_name: currency_value_format
  }

  dimension: standard_deposit_refund_amount {
    type: number
    group_label: "Standard EOR deposits"
    sql: ${TABLE}."STANDARD_DEPOSIT_REFUND_AMOUNT" ;;
    value_format_name: decimal_2
  }

  dimension: standard_deposit_refund_amount_usd {
    type: number
    group_label: "Standard EOR deposits"
    sql: ${TABLE}."STANDARD_DEPOSIT_REFUND_AMOUNT_USD" ;;
    value_format_name: negative_currency_value_format
  }

  dimension: standard_deposit_refund_currency {
    type: string
    group_label: "Standard EOR deposits"
    sql: ${TABLE}."STANDARD_DEPOSIT_REFUND_CURRENCY" ;;
  }

  dimension_group: standard_deposit_refund_invoice_issued {
    type: time
    group_label: "Standard EOR deposits"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."STANDARD_DEPOSIT_REFUND_INVOICE_ISSUED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: standard_deposit_refund_invoice_paid {
    type: time
    group_label: "Standard EOR deposits"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."STANDARD_DEPOSIT_REFUND_INVOICE_PAID_AT" ;;
  }

  dimension: total_deposit_net_position_amount_usd {
    type: number
    group_label: "Net positions [USD]"
    sql: ${TABLE}."TOTAL_DEPOSIT_NET_POSITION_AMOUNT_USD" ;;
    value_format_name: currency_value_format
  }

  dimension: was_any_deposit_collected {
    type: yesno
    sql: ${TABLE}."WAS_ANY_DEPOSIT_COLLECTED" ;;
  }

#########################
#---CUSTOM DIMENSIONS---#
#########################

  dimension: accrual_and_severance_deposit_net_position_amount_usd {
    type: number
    group_label: "Net positions [USD]"
    sql: coalesce(${accrual_deposit_amount_usd}, 0) + coalesce(${severance_deposit_amount_usd}, 0) + coalesce(${accrual_and_severance_deposit_refund_amount_usd}, 0) ;;
    value_format_name: currency_value_format
  }


################
#---MEASURES---#
################

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: sum_standard_deposit_amount_usd {
    type: sum
    group_label: "Expected standard EOR deposits"
    sql: ${standard_deposit_amount_usd} ;;
    drill_fields: [detail*]
    value_format_name: currency_value_format
  }

  measure: sum_standard_deposit_amount {
    type: sum
    group_label: "Expected standard EOR deposits"
    sql: ${standard_deposit_amount} ;;
    drill_fields: [detail*]
    value_format_name: million_thousand_value_format
  }

  measure: sum_accrual_deposit_amount_usd {
    type: sum
    group_label: "Accrual and severance deposits"
    sql: ${accrual_deposit_amount_usd} ;;
    drill_fields: [detail*]
    value_format_name: currency_value_format
  }

  measure: sum_accrual_deposit_amount {
    type: sum
    group_label: "Accrual and severance deposits"
    sql: ${accrual_deposit_amount} ;;
    drill_fields: [detail*]
    value_format_name: million_thousand_value_format
  }

  measure: sum_severance_deposit_amount_usd {
    type: sum
    sql: ${severance_deposit_amount_usd} ;;
    group_label: "Accrual and severance deposits"
    drill_fields: [detail*]
    value_format_name: currency_value_format
  }

  measure: sum_severance_deposit_amount {
    type: sum
    sql: ${severance_deposit_amount} ;;
    group_label: "Accrual and severance deposits"
    drill_fields: [detail*]
    value_format_name: million_thousand_value_format
  }

  measure: sum_shield_deposit_amount_usd {
    type: sum
    group_label: "Shield deposits"
    sql: ${shield_deposit_amount_usd} ;;
    drill_fields: [detail*]
    value_format_name: currency_value_format
  }

  measure: sum_shield_deposit_amount {
    type: sum
    group_label: "Shield deposits"
    sql: ${shield_deposit_amount} ;;
    drill_fields: [detail*]
    value_format_name: million_thousand_value_format
  }

  measure: sum_expected_standard_deposit_amount_usd {
    type: sum
    group_label: "Expected standard EOR deposits"
    sql: ${expected_standard_deposit_amount_usd} ;;
    drill_fields: [detail*]
    value_format_name: currency_value_format
  }

  measure: sum_expected_standard_deposit_amount {
    type: sum
    group_label: "Expected standard EOR deposits"
    sql: ${expected_standard_deposit_amount} ;;
    drill_fields: [detail*]
    value_format_name: million_thousand_value_format
  }

  measure: sum_standard_deposit_refund_amount_usd {
    type: sum
    group_label: "Standard EOR deposits"
    sql: ${standard_deposit_refund_amount_usd} ;;
    drill_fields: [detail*]
    value_format_name: negative_currency_value_format
  }

  measure: sum_standard_deposit_refund_amount {
    type: sum
    group_label: "Standard EOR deposits"
    sql: ${standard_deposit_refund_amount} ;;
    drill_fields: [detail*]
    value_format_name: negative_million_thousand_value_format
  }

  measure: sum_accrual_and_severance_deposit_refund_amount_usd {
    type: sum
    group_label: "Accrual and severance deposits"
    sql: ${accrual_and_severance_deposit_refund_amount_usd} ;;
    drill_fields: [detail*]
    value_format_name: negative_currency_value_format
  }

  measure: sum_accrual_and_severance_deposit_refund_amount {
    type: sum
    group_label: "Accrual and severance deposits"
    sql: ${accrual_and_severance_deposit_refund_amount} ;;
    drill_fields: [detail*]
    value_format_name: negative_million_thousand_value_format
  }

  measure: sum_shield_deposit_refund_amount_usd {
    type: sum
    group_label: "Shield deposits"
    sql: ${shield_deposit_refund_amount_usd} ;;
    drill_fields: [detail*]
    value_format_name: negative_currency_value_format
  }

  measure: sum_shield_deposit_refund_amount {
    type: sum
    group_label: "Shield deposits"
    sql: ${shield_deposit_refund_amount} ;;
    drill_fields: [detail*]
    value_format_name: negative_million_thousand_value_format
  }

  measure: sum_standard_deposit_net_position_amount_usd {
    type: sum
    group_label: "Net positions [USD]"
    sql: ${standard_deposit_net_position_amount_usd} ;;
    drill_fields: [detail*]
    value_format_name: currency_value_format
  }

  measure: sum_shield_deposit_net_position_amount_usd {
    type: sum
    group_label: "Net positions [USD]"
    sql: ${shield_deposit_net_position_amount_usd} ;;
    drill_fields: [detail*]
    value_format_name: currency_value_format
  }

  measure: sum_accrual_and_severance_deposit_net_position_amount_usd {
    type: sum
    group_label: "Net positions [USD]"
    sql: ${accrual_and_severance_deposit_net_position_amount_usd} ;;
    drill_fields: [detail*]
    value_format_name: currency_value_format
  }

  measure: sum_total_deposit_net_position_amount_usd {
    type: sum
    group_label: "Net positions [USD]"
    sql: ${total_deposit_net_position_amount_usd} ;;
    drill_fields: [detail*]
    value_format_name: currency_value_format
  }


############
#---SETS---#
############

  set: detail {
    fields: [
      eor_contract_id,
      contract_id,
      contract.admin_dash_link,
      was_any_deposit_collected,
      accrual_deposit_amount_usd,
      severance_deposit_amount_usd,
      standard_deposit_amount_usd,
      expected_standard_deposit_amount_usd,
      shield_deposit_amount_usd,
      accrual_and_severance_deposit_refund_amount_usd,
      standard_deposit_refund_amount_usd,
      shield_deposit_refund_amount_usd,
      standard_deposit_net_position_amount_usd,
      shield_deposit_net_position_amount_usd,
      total_deposit_net_position_amount_usd
    ]
  }

}
