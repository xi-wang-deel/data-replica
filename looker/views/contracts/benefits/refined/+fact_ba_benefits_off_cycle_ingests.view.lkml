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

  measure: sum_employee_period_contribution {
    type: sum
    sql: ${final_employee_contribution} ;;
    description: "Sum of the employee period contribution"
  }

  measure: sum_client_period_contribution {
    type: sum
    sql: ${final_client_contribution} ;;
    description: "Sum of the client period contribution"
  }

}
