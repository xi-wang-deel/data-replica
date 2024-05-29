include: "/looker/views/dbt_deel_adjustments/base/unified_adjustments.view.lkml"

view: +unified_adjustments {


##################
#---VIEW ADMIN---#
##################

## Owner: Bohdan Karasov
## Created date: 05/21/24
## Updated date: 05/21/24
## Description: Table surfacing expense adjustments made on an invoice along with organization and team information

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

#################
#--- MEASURES ---#
#################

#{

  measure: count_active_organizations {
    type: count_distinct
    sql: ${fact_contracts.organization_id} ;;
    description: "The distinct number of organizations submitted adjustments"
    drill_fields: [detail*]
  }

  measure: count_adjustments_submitted {
    type: count_distinct
    sql: ${adjustments_id} ;;
    description: "The number of submitted adjustments"
    drill_fields: [detail*]
  }

  measure: count_adjustments_approved {
    type: count_distinct
    sql: ${adjustments_id} ;;
    description: "The number of approved adjustments"
    filters: [adjustment_status: "APPROVED"]
    drill_fields: [detail*]
  }

  measure: pct_adjustments_approved {
    type: number
    sql: div0(${count_adjustments_approved}, ${count_adjustments_submitted}) ;;
    value_format_name: percent_1
    description: "The share of submitted adjustments"
    drill_fields: [detail*]
  }

  measure: total_amount_submitted_local_currency {
    type: sum
    sql: ${adjustment_amount} ;;
    value_format_name: decimal_2
    description: "The sum of submitted adjustments amounts in local currency"
    drill_fields: [detail*]
  }

  measure: total_amount_approved_local_currency {
    type: sum
    sql: ${adjustment_amount} ;;
    value_format_name: decimal_2
    description: "The sum of submitted approved amounts in local currency"
    drill_fields: [detail*]
    filters: [adjustment_status: "APPROVED"]
  }

  measure: avg_amount_submitted_local_currency {
    type: average
    sql: ${adjustment_amount} ;;
    value_format_name: decimal_2
    description: "The average amount of adjustment submitted in local currency"
    drill_fields: [detail*]
  }

  measure: avg_amount_approved_local_currency {
    type: average
    sql: ${adjustment_amount} ;;
    value_format_name: decimal_2
    description: "The average amount of adjustment approved in local currency"
    drill_fields: [detail*]
    filters: [adjustment_status: "APPROVED"]
  }
#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
