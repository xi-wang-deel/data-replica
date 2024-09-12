include: "/looker/views/dbt_treasury/base/dim_treasury_transfers.view.lkml"
view: +dim_treasury_transfers {


##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2024-09-12
## Updated date: 2024-09-12


##################
#---PARAMETERS---#
##################

#{
  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }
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

#################
#--- MEASURES ---#
#################

#{
  measure: count_transfers {
    type: count_distinct
    value_format_name: decimal_0
    description: "Count of vendor_payment_id"
    sql: ${transfers_id} ;;
  }
  measure: count_failed_transfers {
    type: count_distinct
    value_format_name: decimal_0
    description: "Count of vendor_payment_id, where status = 'FAILED'"
    sql: iff(${status} = 'FAILED', ${transfers_id}, null) ;;
  }
  measure: pct_failed_transfers {
    type: number
    value_format_name: percent_2
    description: "Count of vendor_payment_id, where status = 'FAILED'"
    sql: ${count_failed_transfers} / ${count_transfers} ;;
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
