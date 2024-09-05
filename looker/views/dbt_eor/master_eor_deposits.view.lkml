# view: master_eor_deposits {
#   sql_table_name:
#     -- if dev -- dev_analytics.dbt_eor.master_eor_deposits
#     -- if prod -- analytics.dbt_eor.master_eor_deposits
#     ;;

#   dimension: accrual_and_severance_deposit_refund_amount {
#     type: number
#     sql: ${TABLE}."ACCRUAL_AND_SEVERANCE_DEPOSIT_REFUND_AMOUNT" ;;
#     value_format_name: decimal_2
#   }

#   dimension: accrual_and_severance_deposit_refund_amount_usd {
#     type: number
#     sql: ${TABLE}."ACCRUAL_AND_SEVERANCE_DEPOSIT_REFUND_AMOUNT_USD" ;;
#     value_format_name: negative_currency_value_format
#   }

#   dimension: accrual_and_severance_deposit_refund_currency {
#     type: string
#     sql: ${TABLE}."ACCRUAL_AND_SEVERANCE_DEPOSIT_REFUND_CURRENCY" ;;
#   }

#   dimension_group: accrual_and_severance_deposit_refund_invoice_issued {
#     type: time
#     timeframes: [
#       raw,
#       time,
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: CAST(${TABLE}."ACCRUAL_AND_SEVERANCE_DEPOSIT_REFUND_INVOICE_ISSUED_AT" AS TIMESTAMP_NTZ) ;;
#   }

#   dimension_group: accrual_and_severance_deposit_refund_invoice_paid {
#     type: time
#     timeframes: [
#       raw,
#       time,
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: ${TABLE}."ACCRUAL_AND_SEVERANCE_DEPOSIT_REFUND_INVOICE_PAID_AT" ;;
#   }

#   dimension: accrual_deposit_amount {
#     type: number
#     sql: ${TABLE}."ACCRUAL_DEPOSIT_AMOUNT" ;;
#     value_format_name: decimal_2
#   }

#   dimension: accrual_deposit_amount_usd {
#     type: number
#     sql: ${TABLE}."ACCRUAL_DEPOSIT_AMOUNT_USD" ;;
#   }

#   dimension_group: accrual_deposit_first_invoice_issued {
#     type: time
#     timeframes: [
#       raw,
#       time,
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: CAST(${TABLE}."ACCRUAL_DEPOSIT_FIRST_INVOICE_ISSUED_AT" AS TIMESTAMP_NTZ) ;;
#   }

#   dimension_group: accrual_deposit_first_invoice_paid {
#     type: time
#     timeframes: [
#       raw,
#       time,
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: ${TABLE}."ACCRUAL_DEPOSIT_FIRST_INVOICE_PAID_AT" ;;
#   }

#   dimension: contract_id {
#     type: number
#     sql: ${TABLE}."CONTRACT_ID" ;;
#   }

#   dimension: count_accrual_and_severance_deposit_refund_invoices_paid {
#     type: number
#     value_format_name: id
#     sql: ${TABLE}."COUNT_ACCRUAL_AND_SEVERANCE_DEPOSIT_REFUND_INVOICES_PAID" ;;
#   }

#   dimension: count_accrual_deposit_installments_paid {
#     type: number
#     value_format_name: id
#     sql: ${TABLE}."COUNT_ACCRUAL_DEPOSIT_INSTALLMENTS_PAID" ;;
#   }

#   dimension: count_severance_deposit_installments_paid {
#     type: number
#     value_format_name: id
#     sql: ${TABLE}."COUNT_SEVERANCE_DEPOSIT_INSTALLMENTS_PAID" ;;
#   }

#   dimension: count_shield_deposit_invoices_paid {
#     type: number
#     value_format_name: id
#     sql: ${TABLE}."COUNT_SHIELD_DEPOSIT_INVOICES_PAID" ;;
#   }

#   dimension: count_standard_deposit_invoices_paid {
#     type: number
#     value_format_name: id
#     sql: ${TABLE}."COUNT_STANDARD_DEPOSIT_INVOICES_PAID" ;;
#   }

#   dimension: count_standard_deposit_refund_invoices_paid {
#     type: number
#     value_format_name: id
#     sql: ${TABLE}."COUNT_STANDARD_DEPOSIT_REFUND_INVOICES_PAID" ;;
#   }

#   dimension: contract_currency {
#     type: string
#     sql: ${TABLE}."CURRENCY" ;;
#   }

#   dimension: deposit_type {
#     type: string
#     sql: ${TABLE}."DEPOSIT_TYPE" ;;
#   }

#   dimension: eor_contract_id {
#     type: number
#     sql: ${TABLE}."EOR_CONTRACT_ID" ;;
#   }

#   dimension: expected_standard_deposit_amount {
#     type: number
#     sql: ${TABLE}."EXPECTED_STANDARD_DEPOSIT_AMOUNT" ;;
#     value_format_name: decimal_2
#   }

#   dimension: expected_standard_deposit_amount_usd {
#     type: number
#     sql: ${TABLE}."EXPECTED_STANDARD_DEPOSIT_AMOUNT_USD" ;;
#     value_format_name: currency_value_format
#   }

#   dimension: expected_standard_deposit_currency {
#     type: string
#     sql: ${TABLE}."EXPECTED_STANDARD_DEPOSIT_CURRENCY" ;;
#   }

#   dimension_group: expected_standard_deposit_invoice_issued {
#     type: time
#     timeframes: [
#       raw,
#       time,
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: CAST(${TABLE}."EXPECTED_STANDARD_DEPOSIT_INVOICE_ISSUED_AT" AS TIMESTAMP_NTZ) ;;
#   }

#   dimension: severance_deposit_amount {
#     type: number
#     sql: ${TABLE}."SEVERANCE_DEPOSIT_AMOUNT" ;;
#     value_format_name: decimal_2
#   }

#   dimension: severance_deposit_amount_usd {
#     type: number
#     sql: ${TABLE}."SEVERANCE_DEPOSIT_AMOUNT_USD" ;;
#     value_format_name: currency_value_format
#   }

#   dimension_group: severance_deposit_first_invoice_issued {
#     type: time
#     timeframes: [
#       raw,
#       time,
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: CAST(${TABLE}."SEVERANCE_DEPOSIT_FIRST_INVOICE_ISSUED_AT" AS TIMESTAMP_NTZ) ;;
#   }

#   dimension_group: severance_deposit_first_invoice_paid {
#     type: time
#     timeframes: [
#       raw,
#       time,
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: ${TABLE}."SEVERANCE_DEPOSIT_FIRST_INVOICE_PAID_AT" ;;
#   }

#   dimension: shield_deposit_amount {
#     type: number
#     sql: coalesce(${TABLE}."SHIELD_DEPOSIT_AMOUNT", 0) ;;
#     value_format_name: decimal_2
#   }

#   dimension: shield_deposit_amount_usd {
#     type: number
#     sql: ${TABLE}."SHIELD_DEPOSIT_AMOUNT_USD" ;;
#     value_format_name: currency_value_format
#   }

#   dimension: shield_deposit_currency {
#     type: string
#     sql: ${TABLE}."SHIELD_DEPOSIT_CURRENCY" ;;
#   }

#   dimension_group: shield_deposit_first_invoice_issued {
#     type: time
#     timeframes: [
#       raw,
#       time,
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: CAST(${TABLE}."SHIELD_DEPOSIT_FIRST_INVOICE_ISSUED_AT" AS TIMESTAMP_NTZ) ;;
#   }

#   dimension_group: shield_deposit_first_invoice_paid {
#     type: time
#     timeframes: [
#       raw,
#       time,
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: ${TABLE}."SHIELD_DEPOSIT_FIRST_INVOICE_PAID_AT" ;;
#   }

#   dimension: shield_deposit_net_position_amount_usd {
#     type: number
#     sql: ${TABLE}."SHIELD_DEPOSIT_NET_POSITION_AMOUNT_USD" ;;
#     value_format_name: currency_value_format
#   }

#   dimension: shield_deposit_refund_amount {
#     type: number
#     sql: ${TABLE}."SHIELD_DEPOSIT_REFUND_AMOUNT" ;;
#     value_format_name: decimal_2
#   }

#   dimension: shield_deposit_refund_amount_usd {
#     type: number
#     sql: ${TABLE}."SHIELD_DEPOSIT_REFUND_AMOUNT_USD" ;;
#     value_format_name: negative_currency_value_format
#   }

#   dimension: shield_deposit_refund_currency {
#     type: string
#     sql: ${TABLE}."SHIELD_DEPOSIT_REFUND_CURRENCY" ;;
#   }

#   dimension_group: shield_deposit_refund_paid {
#     type: time
#     timeframes: [
#       raw,
#       time,
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: ${TABLE}."SHIELD_DEPOSIT_REFUND_PAID_AT" ;;
#   }

#   dimension: standard_deposit_amount {
#     type: number
#     sql: ${TABLE}."STANDARD_DEPOSIT_AMOUNT" ;;
#     value_format_name: decimal_2
#   }

#   dimension: standard_deposit_amount_usd {
#     type: number
#     sql: ${TABLE}."STANDARD_DEPOSIT_AMOUNT_USD" ;;
#     value_format_name: currency_value_format
#   }

#   dimension: standard_deposit_currency {
#     type: string
#     sql: ${TABLE}."STANDARD_DEPOSIT_CURRENCY" ;;
#   }

#   dimension_group: standard_deposit_invoice_issued_at {
#     type: time
#     timeframes: [
#       raw,
#       time,
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: CAST(${TABLE}."STANDARD_DEPOSIT_INVOICE_ISSUED_AT" AS TIMESTAMP_NTZ) ;;
#   }

#   dimension_group: standard_deposit_invoice_paid {
#     type: time
#     timeframes: [
#       raw,
#       time,
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: ${TABLE}."STANDARD_DEPOSIT_INVOICE_PAID_AT" ;;
#   }

#   dimension: standard_deposit_net_position_amount_usd {
#     type: number
#     sql: ${TABLE}."STANDARD_DEPOSIT_NET_POSITION_AMOUNT_USD" ;;
#     value_format_name: currency_value_format
#   }

#   dimension: standard_deposit_refund_amount {
#     type: number
#     sql: ${TABLE}."STANDARD_DEPOSIT_REFUND_AMOUNT" ;;
#     value_format_name: decimal_2
#   }

#   dimension: standard_deposit_refund_amount_usd {
#     type: number
#     sql: ${TABLE}."STANDARD_DEPOSIT_REFUND_AMOUNT_USD" ;;
#     value_format_name: negative_currency_value_format
#   }

#   dimension: standard_deposit_refund_currency {
#     type: string
#     sql: ${TABLE}."STANDARD_DEPOSIT_REFUND_CURRENCY" ;;
#   }

#   dimension_group: standard_deposit_refund_invoice_issued {
#     type: time
#     timeframes: [
#       raw,
#       time,
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: CAST(${TABLE}."STANDARD_DEPOSIT_REFUND_INVOICE_ISSUED_AT" AS TIMESTAMP_NTZ) ;;
#   }

#   dimension_group: standard_deposit_refund_invoice_paid {
#     type: time
#     timeframes: [
#       raw,
#       time,
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: ${TABLE}."STANDARD_DEPOSIT_REFUND_INVOICE_PAID_AT" ;;
#   }

#   dimension: total_deposit_net_position_amount_usd {
#     type: number
#     sql: ${TABLE}."TOTAL_DEPOSIT_NET_POSITION_AMOUNT_USD" ;;
#     value_format_name: currency_value_format
#   }

#   dimension: was_any_deposit_collected {
#     type: yesno
#     sql: ${TABLE}."WAS_ANY_DEPOSIT_COLLECTED" ;;
#   }

# #########################
# #---CUSTOM DIMENSIONS---#
# #########################

#   dimension: accrual_and_severance_deposit_net_position_amount_usd {
#     type: number
#     sql: coalesce(${accrual_deposit_amount_usd}, 0) + coalesce(${severance_deposit_amount_usd}, 0) + coalesce(${accrual_and_severance_deposit_refund_amount_usd}, 0) ;;
#     value_format_name: currency_value_format
#   }


# ################
# #---MEASURES---#
# ################

#   measure: count {
#     type: count
#     drill_fields: [detail*]
#   }

#   measure: sum_standard_deposit_amount_usd {
#     type: sum
#     sql: ${standard_deposit_amount_usd} ;;
#     drill_fields: [detail*]
#     value_format_name: currency_value_format
#   }

#   measure: sum_accrual_deposit_amount_usd {
#     type: sum
#     sql: ${accrual_deposit_amount_usd} ;;
#     drill_fields: [detail*]
#     value_format_name: currency_value_format
#   }

#   measure: sum_severance_deposit_amount_usd {
#     type: sum
#     sql: ${severance_deposit_amount_usd} ;;
#     drill_fields: [detail*]
#     value_format_name: currency_value_format
#   }

#   measure: sum_shield_deposit_amount_usd {
#     type: sum
#     sql: ${shield_deposit_amount_usd} ;;
#     drill_fields: [detail*]
#     value_format_name: currency_value_format
#   }

#   measure: sum_expected_standard_deposit_amount_usd {
#     type: sum
#     sql: ${expected_standard_deposit_amount_usd} ;;
#     drill_fields: [detail*]
#     value_format_name: currency_value_format
#   }

#   measure: sum_standard_deposit_refund_amount_usd {
#     type: sum
#     sql: ${standard_deposit_refund_amount_usd} ;;
#     drill_fields: [detail*]
#     value_format_name: negative_currency_value_format
#   }

#   measure: sum_accrual_and_severance_deposit_refund_amount_usd {
#     type: sum
#     sql: ${accrual_and_severance_deposit_refund_amount_usd} ;;
#     drill_fields: [detail*]
#     value_format_name: negative_currency_value_format
#   }

#   measure: sum_shield_deposit_refund_amount_usd {
#     type: sum
#     sql: ${shield_deposit_refund_amount_usd} ;;
#     drill_fields: [detail*]
#     value_format_name: negative_currency_value_format
#   }

#   measure: sum_standard_deposit_net_position_amount_usd {
#     type: sum
#     sql: ${standard_deposit_net_position_amount_usd} ;;
#     drill_fields: [detail*]
#     value_format_name: currency_value_format
#   }

#   measure: sum_shield_deposit_net_position_amount_usd {
#     type: sum
#     sql: ${shield_deposit_net_position_amount_usd} ;;
#     drill_fields: [detail*]
#     value_format_name: currency_value_format
#   }

#   measure: sum_accrual_and_severance_deposit_net_position_amount_usd {
#     type: sum
#     sql: ${accrual_and_severance_deposit_net_position_amount_usd} ;;
#     drill_fields: [detail*]
#     value_format_name: currency_value_format
#   }

#   measure: sum_total_deposit_net_position_amount_usd {
#     type: sum
#     sql: ${total_deposit_net_position_amount_usd} ;;
#     drill_fields: [detail*]
#     value_format_name: currency_value_format
#   }


# ############
# #---SETS---#
# ############

#   set: detail {
#     fields: [
#       eor_contract_id,
#       contract_id,
#       contract.admin_dash_link,
#       was_any_deposit_collected,
#       accrual_deposit_amount_usd,
#       severance_deposit_amount_usd,
#       standard_deposit_amount_usd,
#       expected_standard_deposit_amount_usd,
#       shield_deposit_amount_usd,
#       accrual_and_severance_deposit_refund_amount_usd,
#       standard_deposit_refund_amount_usd,
#       shield_deposit_refund_amount_usd,
#       standard_deposit_net_position_amount_usd,
#       shield_deposit_net_position_amount_usd,
#       total_deposit_net_position_amount_usd
#     ]
#   }

# }
