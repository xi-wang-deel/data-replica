include: "../base/netsuite_transaction_lines_ar_analytics_mapping.view.lkml"

view: +netsuite_transaction_lines_ar_analytics_mapping {

##################
#---VIEW ADMIN---#
##################

## Owner: Mattia Bolognesi
## Created date: 09/26/25
## Updated date: 09/26/25
## Description: Refined view for AR Analytics Mapping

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

  measure: total_entries {
    type: count_distinct
    sql: ${unique_key} ;;
    label: "Total Entries"
    value_format_name: decimal_0
    description: "Count of unique entries"
  }

  measure: total_amount_usd {
    type: sum
    sql: ${amount_usd} ;;
    label: "Total Amount (USD)"
    value_format_name: usd
    description: "Sum of amount_usd"
  }

#}
}