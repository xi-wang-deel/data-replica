include: "../base/rpt_country_manager_benefits_report_thanksben_allianz.view.lkml"
view: +rpt_country_manager_benefits_report_thanksben_allianz {


##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date:05/07/25;;
## Updated date:05/07/25;;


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
  measure: sum_g2n {
    type: number
    value_format_name: decimal_2
    sql: ${g2n} ;;
    description: "Sum of net addition and healthcare benefit in kind for the contract and month"
  }

  measure: sum_invoice_health_allowance_plan_cost {
    type: sum
    value_format_name: decimal_2
    sql: ${invoice_health_allowance_plan_cost} ;;
    description: "Invoiced cost for the health allowance plan, adjusted to 95% of the original total"
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
