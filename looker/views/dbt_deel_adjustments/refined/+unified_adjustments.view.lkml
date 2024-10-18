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
    group_label: "Count Measures"
    type: count_distinct
    sql: ${dim_contracts.organization_id} ;;
    description: "The distinct number of organizations submitted adjustments."
    drill_fields: [detail*]
  }

  measure: count_adjustments_submitted {
    group_label: "Count Measures"
    type: count_distinct
    sql: ${adjustments_id} ;;
    description: "The number of submitted adjustments."
    drill_fields: [detail*]
  }

  measure: count_adjustments_approved {
    group_label: "Count Measures"
    type: count_distinct
    sql: ${adjustments_id} ;;
    description: "The number of approved, reimbursed and disburse scheduled adjustments."
    filters: [adjustment_status: "APPROVED, REIMBURSED, DISBURSE_SCHEDULED"]
    drill_fields: [detail*]
  }

  measure: pct_adjustments_approved {
    group_label: "Percentage Measures"
    type: number
    sql: div0(${count_adjustments_approved}, ${count_adjustments_submitted}) ;;
    value_format_name: percent_1
    description: "The share of approved, reimbursed and disburse scheduled adjustments."
    drill_fields: [detail*]
  }

  measure: total_adjustment_amount_usd {
    group_label: "Sum Measures"
    type: sum
    sql: ${adjustment_amount_usd} ;;
    value_format_name: usd
    description: "The sum of submitted amounts in USD converted on date when adjustment created."
    drill_fields: [detail*]
  }

  measure: avg_adjustment_amount_usd {
    group_label: "Average Measures"
    type: average
    sql: ${adjustment_amount_usd} ;;
    value_format_name: usd
    description: "The average amount of adjustment submitted in USD converted on date when adjustment created."
    drill_fields: [detail*]
  }

  measure: count_adjustments_verified_by_ai {
    group_label: "Count Measures"
    type: count_distinct
    sql: ${adjustments_id} ;;
    description: "The number of verified adjustments by AI"
    filters: [is_last_verification_done_by_ai: "true"]
    drill_fields: [detail*]
  }

  measure: pct_adjustments_verified_by_ai {
    group_label: "Percentage Measures"
    type: number
    sql: div0(${count_adjustments_verified_by_ai}, ${count_adjustments_submitted}) ;;
    value_format_name: percent_1
    description: "The share of verified adjustments by AI."
    drill_fields: [detail*]
  }

  measure: count_adjustments_verified_by_odp {
    group_label: "Count Measures"
    type: count_distinct
    sql: ${adjustments_id} ;;
    description: "The number of verified adjustments by ODP."
    filters: [on_demand_payroll_id: "NOT NULL"]
    drill_fields: [detail*]
  }

  measure: pct_adjustments_verified_by_odp {
    group_label: "Percentage Measures"
    type: number
    sql: div0(${count_adjustments_verified_by_odp}, ${count_adjustments_submitted}) ;;
    value_format_name: percent_1
    description: "The share of verified adjustments by ODP."
    drill_fields: [detail*]
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
