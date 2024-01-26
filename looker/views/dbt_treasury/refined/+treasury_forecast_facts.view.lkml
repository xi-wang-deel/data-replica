include: "/looker/views/dbt_treasury/base/treasury_forecast_facts.view.lkml"

view: +treasury_forecast_facts {

##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2024-01-24
## Updated date: 2024-01-24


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
  dimension: amount {}

#}

#################
#--- MEASURES ---#
#################

#{
    measure: sum_amount {
      type: sum
      value_format_name: million_thousand_value_format
      sql: ${amount} ;;
    }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}



}
