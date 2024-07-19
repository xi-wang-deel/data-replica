include: "/looker/views/dbt_treasury/base/rpt_client_balance_prefunding_daily_balance.view.lkml"

view: +rpt_client_balance_prefunding_daily_balance {

##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2024-07-18
## Updated date: 2024-07-18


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

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
#}

#################
#--- MEASURES ---#
#################

#{
  measure: total_balance_eod_usd {
    type: sum
    value_format_name: currency_value_format
    description: ""
    sql: ${balance_eod_usd};;
  }
  measure: total_projected_interest_revenue_usd {
    type: sum
    value_format_name: currency_value_format
    description: ""
    sql: ${projected_interest_revenue_usd};;
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}



}
