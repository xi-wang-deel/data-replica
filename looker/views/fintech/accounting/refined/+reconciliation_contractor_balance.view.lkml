include: "../base/reconciliation_contractor_balance.view.lkml"
view: +reconciliation_contractor_balance {


##################
#---VIEW ADMIN---#
##################

## Owner:'ANTONIN_JANMOT' ;;
## Created date:02/18/25;;
## Updated date:02/18/25;;


##################
#---PARAMETERS---#
##################

#{
  parameter: min_date_parameter {
    type: date
    group_label: "Date Filter Parameters"
    description: "Use this field to select the minimum date to include."
  }

  parameter: max_date_parameter {
    type: date
    group_label: "Date Filter Parameters"
    description: "Use this field to select the maximum date to include."
  }

#}

############
#---SETS---#
############

#{
  set: detail {
    fields: [
        profile_id,
        balance_date,
        platform_balance_usd,
        ns_balance_usd,
        diff_usd,
        is_amount_consistent,
        is_contractor_blocked
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: is_date_within_parameters {
    type: yesno
    sql: (${balance_date} is not null
            and coalesce({% parameter min_date_parameter %} <= ${balance_date}, true)
            and coalesce({% parameter max_date_parameter %} > ${balance_date}, true)) ;;
    description: "Is the balance between Min/Max parameters."
  }

  dimension: date_filter {
    type: yesno
    group_label: "Date Filter Field"
    sql:
      iff(coalesce(${is_date_within_parameters}, false), true, false) ;;
    description: "If balance date is within Min/Max parameters."
  }

  dimension: is_balance_on_max_date {
    type: yesno
    sql: (${balance_date} is not null
            and coalesce({% parameter max_date_parameter %} = dateadd(day, 1, ${balance_date}), true)) ;;
    description: "If balance date is on Max date parameters."
  }

  dimension: ns_dynamic_daily_transaction_amount_usd {
    type: number
    sql: iff(${is_date_within_parameters}, ${ns_daily_transaction_amount_usd}, null) ;;
    description: "Running balance from netsuite between min and max date."
  }

  dimension: platform_dynamic_daily_transaction_amount_usd {
    type: number
    sql: iff(${is_date_within_parameters}, ${platform_daily_transaction_amount_usd}, null) ;;
    description: "Running balance from platform between min and max date."
  }

#}

#################
#--- MEASURES ---#
#################

#{


  measure: count {
    type: count_distinct
    sql: ${unique_key} ;;
    value_format_name: decimal_0
    group_label: " Count"
    description: "Count of events"
    drill_fields: [detail*]
  }

  measure: count_amount_consistent {
    type: count_distinct
    sql:  ${unique_key} ;;
    filters: [is_amount_consistent: "yes"]
    value_format_name: decimal_0
    group_label: " Count"
    description: "Count of events, when is_amount_consistent: true"
    drill_fields: [detail*]
  }

  measure: p_amount_consistent {
    type: number
    label: "% of amount consistent transactions"
    sql: ${count_amount_consistent} / ${count} ;;
    value_format_name: percent_1
    group_label: " Count"
    description: "percent of events, when is_amount_consistent: true"
    drill_fields: [detail*]
  }

  measure: total_ns_balance_usd {
    type: sum
    sql: ${ns_balance_usd} ;;
    value_format_name: decimal_0
    description: "Total NS USD amount"
    drill_fields: [detail*]
  }

  measure: total_platform_balance_usd {
    type: sum
    sql: ${platform_balance_usd} ;;
    value_format_name: decimal_0
    description: "Total Platform USD amount"
    drill_fields: [detail*]
  }

  measure: total_diff_usd {
    type: sum
    sql: ${diff_usd} ;;
    value_format_name: decimal_0
    description: "Total diff in USD."
    drill_fields: [detail*]
  }

  measure: total_abs_diff_usd {
    type: sum
    sql: ${abs_diff_usd} ;;
    value_format_name: decimal_0
    description: "Total absolute diff in USD."
    drill_fields: [detail*]
  }

  measure: total_ns_dynamic_daily_transaction_amount_usd {
    type: sum
    sql: ${ns_dynamic_daily_transaction_amount_usd} ;;
    value_format_name: decimal_0
    description: "Total NS daily transaction amount in USD"
    drill_fields: [detail*]
  }

  measure: total_platform_dynamic_daily_transaction_amount_usd {
    type: sum
    sql: ${platform_dynamic_daily_transaction_amount_usd} ;;
    value_format_name: decimal_0
    description: "Total Platform dynamic transaction amount in USD"
    drill_fields: [detail*]
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
