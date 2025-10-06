include: "../base/fact_ba_benefits_off_cycle_ingests.view.lkml"
view: +fact_ba_benefits_off_cycle_ingests {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ARJAN_VERHEIJEN' ;;
## Created date:07/29/25;;
## Updated date:07/29/25;;
## Description:'This is refined view for fact_ba_benefits_off_cycle_ingests';;

#}

##################
#---DIMENSIONS---#
##################

#{

#################
#--- MEASURES ---#
#################

  measure: contract_count {
    type: count_distinct
    sql: ${contract_oid} ;;
  }

  measure: sum_employee_period_contribution_local {
    type: sum
    sql: ${final_employee_contribution_local};;
    description: "Only works when a single currency is selected! Sum of the employee period contribution in local currency"
  }

  measure: sum_client_period_contribution_local {
    type: sum
    sql:${final_client_contribution_local};;
    description: "Only works when a single currency is selected! Sum of the client period contribution in local currency"
  }

  measure: sum_employee_period_contribution_usd {
    type: sum
    sql: ${final_employee_contribution_usd} ;;
    description: "Sum of the employee period contribution in US dollars"
  }

  measure: sum_client_period_contribution_usd {
    type: sum
    sql: ${final_client_contribution_usd} ;;
    description: "Sum of the client period contribution in US dollars"
  }

}
