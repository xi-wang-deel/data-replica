include: "/looker/views/dbt_treasury/base/sardine_transaction_logs.view.lkml"

view: +sardine_transaction_logs {

##################
#---VIEW ADMIN---#
##################

## Owner: Carlos Lopez
## Created date: 2024-12-26
## Updated date: 2024-12-26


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

  measure: count_transactions {
    type: count_distinct
    value_format_name: decimal_0
    sql:   ${sardine_transaction_id};;
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}



}
