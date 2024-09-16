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

  measure: pct_net_realized_commitment {
    type: number
    value_format_name: percent_0
    sql: ${sum_net_realized_commitment} / NULLIF(${sum_committed_revenue}, 0) ;;
    description: "Sum Net Realized Commitment divided by Sum Committed Revenue."
  }

  measure: pct_gross_realized_commitment {
    type: number
    value_format_name: percent_0
    sql: ${sum_gross_realized_commitment} / NULLIF(${sum_committed_revenue}, 0) ;;
    description: "Sum Gross Realized Commitment divided by Sum Committed Revenue."
  }

#}
}
