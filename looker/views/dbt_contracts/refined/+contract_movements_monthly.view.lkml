include: "/looker/views/dbt_contracts/base/contract_movements_monthly.view.lkml"

view: +contract_movements_monthly {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:18/12/23;;
## Updated date:18/12/23;;
## Description:'The derived view file for contract_movements_monthly';;

#}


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

  measure: total_num_converted_contracts_to_eor {
    type: sum
    sql: ${num_converted_contracts_to_eor} ;;
    drill_fields: [detail*]
    description: "Total number of converted contracts to eor"
  }

  measure: total_num_converted_contracts_to_peo {
    type: sum
    sql: ${num_converted_contracts_to_peo} ;;
    drill_fields: [detail*]
    description: "Total number of converted contracts to peo"
  }

  measure: total_num_converted_contracts_to_ic {
    type: sum
    sql: ${num_converted_contracts_to_ic} ;;
    drill_fields: [detail*]
    description: "Total number of converted contracts to ic (including shield)"
  }

  measure: total_num_converted_contracts_to_shield {
    type: sum
    sql: ${num_converted_contracts_to_shield} ;;
    drill_fields: [detail*]
    description: "Total number of converted contracts to shield"
  }

  measure: total_num_converted_contracts_to_hris {
    type: sum
    sql: ${num_converted_contracts_to_hris} ;;
    drill_fields: [detail*]
    description: "Total number of converted contracts to hris"
  }

  measure: total_num_converted_contracts_to_gp {
    type: sum
    sql: ${num_converted_contracts_to_gp} ;;
    drill_fields: [detail*]
    description: "Total number of converted contracts to gp"
  }

  measure: total_number_of_conversions{
    type: sum
    sql: ${num_converted_contracts_to_eor} + ${num_converted_contracts_to_ic} + ${num_converted_contracts_to_gp} + ${num_converted_contracts_to_hris} + ${num_converted_contracts_to_peo} + ${num_converted_contracts_to_shield};;
    drill_fields: [detail*]
    description: "Total number of converted contracts"
  }

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Count distinct organizations"
  }

  measure: total_revenue_change_usd {
    type: sum
    sql: ${revenue_change_usd} ;;
    drill_fields: [detail*]
    description: "Total revenue change in usd"
  }

  measure: total_mrr_change_usd {
    type: sum
    sql: ${avg_monthly_revenue_change_usd} ;;
    drill_fields: [detail*]
    description: "Total average revenue change in usd - approximation of MRR"
  }

  measure: avg_days_of_activity {
    type: average
    sql: ${avg_active_duration} ;;
    drill_fields: [detail*]
    description: "Avg days that the origin contract stayed activated"
  }



#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
