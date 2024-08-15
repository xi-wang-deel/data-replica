include: "/looker/views/dbt_sales/base/rpt_order_form_revenue_comparison_monthly.view.lkml"

view: +rpt_order_form_revenue_comparison_monthly {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Thomas Chan ;;
## Created date: 2024-08-13;;
## Updated date: 2024-08-14;;
## Description: For each expected revenue by primary product, compares revenue actuals each month.;;

#}

##################
#---PARAMETERS---#
##################

#{ -- this enables to expand/collapse the code inside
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

##################
#--- MEASURES ---#
##################

#{

  measure: pct_actuals_to_expected_revenue {
    type: number
    value_format_name: percent_0
    sql: ${sum_revenue_actuals} / NULLIF(${sum_expected_revenue}, 0) ;;
    description: "Sum Revenue Actuals divided by Sum Expected Revenue."
  }

  measure: pct_realized_to_expected_revenue {
    type: number
    value_format_name: percent_0
    sql: ${sum_realized_revenue} / NULLIF(${sum_expected_revenue}, 0) ;;
    description: "Sum Realized Revenue divided by Sum Expected Revenue."
  }

#}
}
