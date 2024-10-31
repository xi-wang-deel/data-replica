include: "/looker/views/dbt_treasury/base/rpt_treasury_liquidity_unpivot.view.lkml"
view: +rpt_treasury_liquidity_unpivot {

##################
#---VIEW ADMIN---#
##################

## Owner: Antonin Janmot
## Created date: 2024-10-25
## Updated date: 2024-10-25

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

  measure: sum_amount_usd {
    type:  sum
    label: "Entity Amount USD"
    value_format_name: currency_value_format
    description: "Amount USD for this given entity"
    sql: ${TABLE}.amount_usd ;;
  }
  measure:  sum_amount_with_sign_usd{
    type:  sum
    label: "Sum Amount with sign USD"
    value_format_name: currency_value_format
    description: "Amount for this given entity name. Is positive if representing holdings, negative if money owed."
    sql: ${TABLE}.amount_with_sign_usd ;;
  }

  measure:  sum_amount_in_million_with_sign_usd{
    type:  sum
    label: "Sum Amount in Million with Sign USD"
    value_format: "\"$\"0.00\" M\""
    description: "Amount for this given entity name. Is positive if representing holdings, negative if money owed."
    sql: ${TABLE}.amount_with_sign_usd / 1000000;;
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{

#}

}
