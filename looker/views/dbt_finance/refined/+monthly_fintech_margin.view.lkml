include: "/looker/views/dbt_finance/base/monthly_fintech_margin.view.lkml"
view: +monthly_fintech_margin {


##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2023-11-28
## Updated date: 2023-11-08


##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{
  set: detail {
    fields: [
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
#}

#################
#--- MEASURES ---#
#################

#{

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

  measure: sum_fx_final_usd_amount {
    type: sum
    sql: ${TABLE}.fx_final_usd_amount ;;
    description: "Total USD amount (final_withdrawal_amount_usd and receiver_amount_usd) for transactions with FX applied."
    value_format_name: currency_value_format
  }

  measure: count_transactions {
    type: sum
    sql: ${TABLE}.count_transactions ;;
    description: "Number of transactions. It counts transaction_id for contractor withdrawals and Deel Cards, invoice_id for payin and intercompany_transaction_id for intercompany"
  }

  measure: fintech_revenue_per_payment {
    type: number
    group_label: "Sum USD - Per Payment"
    sql: ${sum_revenue_usd} / ${count_transactions} ;;
    description: "sum_revenue_usd / count_transactions"
    value_format: "$0.00"
  }
  measure: fintech_cost_per_payment {
    type: number
    group_label: "Sum USD - Per Payment"
    sql: ${sum_cost_usd} / ${count_transactions} ;;
    description: "sum_cost_usd / count_transactions"
    value_format: "$0.00"
  }
  measure: fintech_margin_per_payment {
    type: number
    group_label: "Sum USD - Per Payment"
    sql: ${sum_margin_usd} / ${count_transactions} ;;
    description: "sum_margin_usd / count_transactions"
    value_format: "$0.00"
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
