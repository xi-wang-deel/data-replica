include: "../base/netsuite_reconciliation_events_overview.view.lkml"

view: +netsuite_reconciliation_events_overview {

##################
#---VIEW ADMIN---#
##################

## Owner: Janmot Antonin
## Created date: 06/05/25
## Updated date: 06/05/25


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

##################
#--- MEASURES ---#
##################

#{

  measure: total_platform_amount_usd {
    type: sum
    sql: ${platform_amount_usd} ;;
    label: "Total Platform Amount (USD)"
    value_format_name: decimal_2
    description: "Sum of platform_amount_usd"
  }

  measure: total_netsuite_amount_usd {
    type: sum
    sql: ${netsuite_amount_usd} ;;
    label: "Total Netsuite Amount (USD)"
    value_format_name: usd
    description: "Sum of netsuite_amount_usd"
  }

#}

}
