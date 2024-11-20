include: "/looker/views/dbt_mobility/base/fact_mobility_payment_plans.view.lkml"
view: +fact_mobility_payment_plans {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [payment_plan_id,
      invoice_id,
      process_quote_id]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

  dimension: is_paid {
    type: yesno
    sql: ${payment_status} = 'PAID';;
    description: "Boolean for if the split has been paid"
  }

  dimension: days_to_pay_split {
    type: number
    sql: datediff('days', ${created_at_raw}, ${invoice_paid_at_raw}) ;;
    description: "How many days it took the client to pay the split from quote creation"
  }

  dimension: is_last_split {
    type: yesno
    sql: ${quote_splits} = ${split};;
    description: "Boolean for if the split is the last one"
  }

  dimension: days_to_pay_quote {
    type: number
    sql: case when ${is_last_split} then datediff('days', ${created_at_raw}, ${invoice_paid_at_raw}) end;;
    description: "How many days it took the client to pay the whole quote from quote creation"
  }

#}

#######################
#  CUSTOM MEASURES  #
#######################

#{

  measure: number_quotes {
    type: count_distinct
    sql: ${process_quote_id} ;;
    drill_fields: [detail*]
    description: "Measure for the number of quotes with payment plans"
  }

  measure: number_paid_quotes {
    type: count_distinct
    sql: case when ${is_paid} then ${process_quote_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of paid quotes with payment plans"
  }

  measure: number_splits {
    type: count_distinct
    sql: ${payment_plan_id} ;;
    drill_fields: [detail*]
    description: "Measure for the number of splits"
  }

  measure: number_paid_splits {
    type: count_distinct
    sql: case when ${is_paid} then ${payment_plan_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of splits that have been paid"
  }

  measure: avg_days_to_pay_split {
    type: average
    sql: ${days_to_pay_split} ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
    description: "Average number of days it took for the client to pay the split"
  }

  measure: avg_days_to_pay_quote {
    type: average
    sql: ${days_to_pay_quote} ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
    description: "Average number of days it took for the client to pay the quote"
  }

  measure: total_amount {
    type: sum
    sql: ${amount} ;;
    drill_fields: [detail*]
    description: "Measure for the total amount"
    value_format_name: usd_0
  }


}
