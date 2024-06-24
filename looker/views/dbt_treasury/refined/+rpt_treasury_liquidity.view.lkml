include: "/looker/views/dbt_treasury/base/rpt_treasury_liquidity.view.lkml"

view: +rpt_treasury_liquidity {

##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2023-11-21
## Updated date: 2023-11-21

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
  measure: liquid_cash {
    type:  sum
    label: "Liquid Cash"
    value_format_name: usd
    description: "sum of cash elements; pooling, investments(40%) & psps"
    sql: ${notional_pool_accounts} + ((${long_term_investments} + ${short_medium_term_investments})* 0.4) + ${psp_accounts} ;;
    ##sql: sum(notional_pool_accounts + ((long_term_investments + short_medium_term_investments)* 0.4) + psp_accounts);;
  }

  measure: cash_remaining {
    type:  sum
    label: "Cash Remaining"
    value_format_name: usd
    description: "Liquid Cash minus AP, IC debt, deposits and expected payouts"
    sql: (${notional_pool_accounts} + ((${long_term_investments} + ${short_medium_term_investments})* 0.4) + ${psp_accounts}) -
    (${tms_ap_usd_amount_out} + ((${deposit_usd_running_bal})*0.5) + ((${ic_debt})*0.8) + ${expected_eor_payouts_usd} + ${expected_gp_payouts_usd});;
    ##sql: sum(notional_pool_accounts + ((long_term_investments + short_medium_term_investments)* 0.4) + psp_accounts);;
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{

#}
}
