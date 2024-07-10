include: "/looker/views/dbt_treasury/base/rpt_fx_monthly_activity.view.lkml"

view: +rpt_fx_monthly_activity {

##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2024-07-03
## Updated date: 2024-07-03

##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{

#}

##################
#---DIMENSIONS---#
##################

#{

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
  measure: total_pay_in_lc {
    type: sum
    value_format_name: usd
    sql: ${pay_in_lc} ;;
    description: "Difference between Invoice payment_amount and amount paid to deel from invoices in local currency"
  }

  measure: total_pay_in_usd {
    type: sum
    value_format_name: usd
    sql: ${pay_in_usd} ;;
    description: "Difference between Invoice payment_amount and amount paid to deel from invoices in USD"
  }

  measure: total_withdrawal_lc {
    type: sum
    value_format_name: usd
    sql: ${withdrawal_lc} ;;
    description: "Difference between Withdrawal initial amount and final amount from contractors in local currency"
  }

  measure: total_withdrawal_usd {
    type: sum
    value_format_name: usd
    sql: ${withdrawal_usd} ;;
    description: "Difference between Withdrawal initial amount and final amount from contractors in USD"
  }

  measure: total_lc_sold {
    type: sum
    value_format_name: usd
    sql: ${lc_sold} ;;
    description: "Local currency amount sold in FX trading in"
  }

  measure: total_usd_bought {
    type: sum
    value_format_name: usd
    sql: ${usd_bought} ;;
    description: "USD amount bought in FX trading in"
  }

  measure: total_lc_bought {
    type: sum
    value_format_name: usd
    sql: ${lc_bought} ;;
    description: "Local currency amount bought in FX trading in"
  }

  measure: total_usd_sold {
    type: sum
    value_format_name: usd
    sql: ${usd_sold} ;;
    description: "Local currency sold bought in FX trading in"
  }

  measure: total_hedge_lc {
    type: sum
    value_format_name: usd
    sql: ${hedge_lc} ;;
    description: "Difference between amount bought and sold for each currency in LC"
  }

  measure: total_hedge_usd {
    type: sum
    value_format_name: usd
    sql: ${hedge_usd} ;;
    description: "Difference between amount bought and sold for each currency in USD"
  }

  measure: total_eom_rate {
    type: sum
    value_format_name: usd
    sql: ${eom_rate} ;;
    description: "End of month rate (currency <> USD)"
  }

  measure: sum_fx_lc {
    type: sum
    value_format_name: usd
    sql: ${total_fx_lc} ;;
    description: "Total amount of money transacted (Pay-in + Withdrawal + Hedge) in Local currency"
  }

  measure: sum_fx_usd {
    type: sum
    value_format_name: usd
    sql: ${total_fx_usd} ;;
    description: "Total amount of money transacted (Pay-in + Withdrawal + Hedge) in USD"
  }

  measure: sum_fx_pnl {
    type: sum
    value_format_name: usd
    sql: ${fx_pnl} ;;
    description: "Total amount of money transacted (Pay-in + Withdrawal + Hedge) in Local currency, multiplied by end-of-month FX"
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{

#}
}
