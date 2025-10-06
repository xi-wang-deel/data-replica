include: "../base/fact_ba_benefits.view.lkml"
view: +fact_ba_benefits {

##################
#---VIEW ADMIN---#
##################

## Owner:'MACIEJ_SZTURO' ;;
## Created date:24/06/2025;;
## Updated date:24/06/2025;;
## Description: This is refined view for fact_ba_benefits.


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
  measure: benefit_count {
    type: count
    drill_fields:
          [client_selected_plan_name,
          client_selected_provider_name,
          employee_selected_plan_name,
          employee_selected_provider_name]
  }

  measure: contract_count {
    type: count_distinct
    sql: ${contract_id} ;;
  }

  measure: sum_employee_period_contribution_local_currency {
    type: sum
    sql: ${employee_period_contribution} ;;
    description: "Sum of the employee period contribution - use only when grouped by currency."
  }

  measure: sum_client_period_contribution_local_currency {
    type: sum
    sql: ${client_period_contribution} ;;
    description: "Sum of the client period contribution - use only when grouped by currency."
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
