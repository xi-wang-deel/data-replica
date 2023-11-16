view: monthly_fintech_margin {
  sql_table_name: dbt_finance.monthly_fintech_margin ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'AARON_HOCKEY' ;;
## Created date:11/08/23;;
## Updated date:11/08/23;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: monthly_fintech_margin_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.monthly_fintech_margin_id ;;
    description: "Surrogate key for fintech margins. Uses type, revenue_usd and month"
  }

  dimension: sub_type {
    type: string
    sql: ${TABLE}.sub_type ;;
    description: "categorization of margin sub type"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "overall type of payout"
  }

  dimension: provider {
    type: string
    sql: ${TABLE}.provider ;;
    description: "financial provider"
  }

  dimension: month {
  type: string
  sql: ${TABLE}.month ;;
  description: "month date"
}

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

  measure: total_volumes_usd {
    type: sum
    sql: ${TABLE}.total_volumes_usd ;;
    description: "total volume payments made out in usd"
    value_format_name: currency_value_format
  }

  measure: sum_revenue_usd {
    type: sum
    sql: ${TABLE}.revenue_usd;;
    description: "transactional revenue in USD"
    value_format_name: currency_value_format
  }

  measure: sum_cost_usd {
    type: sum
    sql: ${TABLE}.cost_usd;;
    description: "sum of all fees mostly fixed within each transactional payout"
    value_format_name: currency_value_format
  }

  measure: sum_payment_exchange_fixed_revenue_usd {
    type: sum
    sql: ${TABLE}.payment_exchange_fixed_revenue_usd;;
    description: "payout exchange rate fixed revenue in USD"
    value_format_name: currency_value_format
  }

  measure: sum_margin_usd {
    type: sum
    sql: ${TABLE}.margin_usd ;;
    description: "fintech revenue - fintech costs for each payout"
    value_format_name: currency_value_format
  }

#}

}
