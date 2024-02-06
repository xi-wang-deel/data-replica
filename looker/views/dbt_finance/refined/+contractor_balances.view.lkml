include: "/looker/views/dbt_finance/base/contractor_balances.view.lkml"
view: +contractor_balances {


##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2023-11-28
## Updated date: 2023-12-26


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
  measure: count_distinct_profiles {
    type: count_distinct
    sql: ${profile_id} ;;
    drill_fields: [details*]
  }
  measure: sum_amount_usd {
    type: sum
    value_format_name: decimal_2
    sql: ${amount_usd} ;;
    description: "Sum amount (pay-in and pay-out)"
    drill_fields: [details*]
  }
  measure: avg_amount_usd {
    type: average
    value_format_name: decimal_2
    sql: ${amount_usd} ;;
    description: "Average amount (pay-in and pay-out"
    drill_fields: [details*]
  }
  measure: avg_pay_in_amount_usd {
    type: average
    value_format_name: decimal_2
    sql: iff(${transaction_type} = 'pay_in', ${amount_usd},0) ;;
    description: "Average pay-in amount"
    drill_fields: [details*]
  }
  measure: avg_pay_out_amount_usd {
    type: average
    value_format_name: decimal_2
    sql: iff(${transaction_type} = 'pay_out', ${amount_usd},0) ;;
    description: "Average pay-out amount"
    drill_fields: [details*]
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
