include: "/looker/views/dbt_treasury/base/client_balance_prefunding_transactions.view.lkml"

view: +client_balance_prefunding_transactions {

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
  measure: total_balance_usd {
    type: sum
    value_format_name: currency_value_format
    description: ""
    sql: ${balance_usd};;
  }
  measure: total_amount_usd {
    type: sum
    value_format_name: currency_value_format
    description: ""
    sql: ${amount_usd};;
  }
  measure: total_balance_lc {
    type: sum
    value_format_name: currency_value_format
    description: ""
    sql: ${balance_lc};;
  }
  measure: total_amount {
    type: sum
    value_format_name: currency_value_format
    description: ""
    sql: ${amount};;
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}



}
