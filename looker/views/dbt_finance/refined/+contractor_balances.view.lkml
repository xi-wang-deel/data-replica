include: "/looker/views/dbt_finance/base/contractor_balances.view.lkml"
view: +contractor_balances {


##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2023-11-28
## Updated date: 2025-01-07


##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{
  set: details {
    fields: [
      profile_id,
      transaction_id,
      transaction_type,
      transaction_currency,
      amount_local_currency,
      amount_usd,
      cumulative_sum_amount_local_currency,
      cumulative_sum_amount_usd,
      negative_local_currency_balance_occurrence_counter,
      is_current_balance,
      is_contractor_blocked,
      created_time
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: is_balance_negative {
    type: yesno
    group_label: " Custom dimensions"
    description: "cumulative_sum_amount_local_currency < 0"
    sql: ${cumulative_sum_amount_local_currency} < 0;;
  }

  dimension: is_balance_positive {
    type: yesno
    group_label: " Custom dimensions"
    description: "cumulative_sum_amount_local_currency > 0"
    sql: ${cumulative_sum_amount_local_currency} > 0;;
  }
#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_transactions {
    type: count_distinct
    sql: ${transaction_id} ;;
    description: "Count distinct transaction_id"
    drill_fields: [details*]
  }

  measure: count_distinct_profiles {
    type: count_distinct
    sql: ${profile_id} ;;
    drill_fields: [details*]
  }

  measure: sum_amount_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${amount_usd} ;;
    description: "Sum amount (pay-in and pay-out)"
    drill_fields: [details*]
  }

  measure: avg_amount_usd {
    type: average
    value_format_name: currency_value_format
    sql: ${amount_usd} ;;
    description: "Average amount (pay-in and pay-out"
    drill_fields: [details*]
  }

  measure: avg_pay_in_amount_usd {
    type: average
    value_format_name: currency_value_format
    sql: iff(${transaction_type} = 'pay_in', ${amount_usd},0) ;;
    description: "Average pay-in amount"
    drill_fields: [details*]
  }

  measure: avg_pay_out_amount_usd {
    type: average
    value_format_name: currency_value_format
    sql: iff(${transaction_type} = 'pay_out', ${amount_usd},0) ;;
    description: "Average pay-out amount"
    drill_fields: [details*]
  }

  measure: current_balance_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${cumulative_sum_amount_usd} ;;
    filters: [is_current_balance: "yes"]
    description: "Current contractor balances"
    drill_fields: [details*]
  }

  # data quality

  measure: count_paired_transactions {
    type: count_distinct
    filters: [is_paired_transaction: "Yes"]
    group_label: " Data Quality"
    sql: ${transaction_id} ;;
    description: "Count distinct transaction_id, where is_paired_transaction = true"
    drill_fields: [details*]
  }

  measure: perc_paired_transactions {
    type: number
    sql: ${count_paired_transactions} / ${count_transactions} ;;
    value_format_name: percent_1
    group_label: " Data Quality"
    description: "count_paired_transactions / count_transactions"
  }

  measure: count_amount_consistent_transactions {
    type: count_distinct
    filters: [is_amount_consistent: "Yes"]
    group_label: " Data Quality"
    sql: ${transaction_id} ;;
    description: "Count distinct transaction_id, where is_amount_consistent = true"
    drill_fields: [details*]
  }

  measure: perc_amount_consistent_transactions {
    type: number
    sql: ${count_amount_consistent_transactions} / ${count_transactions} ;;
    value_format_name: percent_1
    group_label: " Data Quality"
    description: "count_amount_consistent_transactions / count_transactions"
  }

  measure: data_freshness {
    type: min
    group_label: "Metadata"
    description: "Data freshness calculated based on the most recent Fivetran sync time, in hours"
    value_format_name: decimal_1
    sql: datediff(minute, ${TABLE}._fivetran_synced, CURRENT_TIMESTAMP()) / 60 ;;
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
