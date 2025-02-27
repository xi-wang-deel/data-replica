include: "../base/revenue_summary.view.lkml"
view: +revenue_summary {

  ##################
  #---VIEW ADMIN---#
  ##################

  ## Owner: Thomas Chan
  ## Created date: 2024-02-22
  ## Updated date: 2025-02-26
  ## Description: View to compare actual revenues and revenue targets, by month and revenue stream.


  ##################
  #---PARAMETERS---#
  ##################

  #{ -- this enables to expand/collapse the code inside
  parameter: date_granularity_param {
    type: unquoted
    allowed_value: {value: "Monthly"}
    allowed_value: {value: "Quarterly"}
    allowed_value: {value: "Yearly"}
  }
  #}

  ############
  #---SETS---#
  ############

  #{
  set: drill_details {
    fields: [
      period_month,
      revenue_stream,
      sum_actual_revenue,
      sum_internal_target_revenue,
      sum_bod_target_revenue
    ]
  }
  #}

  #########################
  #---CUSTOM DIMENSIONS---#
  #########################

  #{
  dimension_group: period {
    type: time
    timeframes: [month, quarter, year]
    sql: concat(${month}, '-01')::date;;
    description: "Period of the revenue or target. Minimum period is month."
  }

  dimension: date_granularity_dynamic {
    description: "Date field that can be set to a specified aggregate level via parameter selection."
    label: "{%
    if date_granularity_param._is_filtered and date_granularity_param._parameter_value == 'Quarterly' %}Quarters{%
    elsif date_granularity_param._is_filtered and date_granularity_param._parameter_value == 'Yearly' %}Years{%
    elsif date_granularity_param._is_filtered and date_granularity_param._parameter_value == 'Monthly' %}Months{%
    else %}Date Granularity Dynamic{%
    endif %}"
    sql:
    {% if date_granularity_param._parameter_value == 'Monthly' %}
      ${period_month}
    {% elsif date_granularity_param._parameter_value == 'Quarterly' %}
      ${period_quarter}
    {% elsif date_granularity_param._parameter_value == 'Yearly' %}
      ${period_year}
    {% else %}
      ${period_month}
    {% endif %} ;;
  }


  dimension: has_internal_target {
    type: yesno
    sql: ${internal_target_revenue} is not null ;;
    description: "Whether an internal target was set. Not all revenue streams and months have targets."
  }

  dimension: has_bod_target {
    label: "Has BoD Target"
    type: yesno
    sql: ${bod_target_revenue} is not null ;;
    description: "Whether a BoD target was set. Not all revenue streams and months have targets."
  }

  dimension: region {
    group_label: "Core Dimensions (DO NOT USE)"
    label: "Region (DO NOT USE)"
    type: string
    sql: null ;;
    description: "DO NOT USE. Internal Targets by Business Controls are not split by region. Filter on this field will result no outputs."
  }

  dimension: sub_region {
    group_label: "Core Dimensions (DO NOT USE)"
    label: "Sub Region (DO NOT USE)"
    type: string
    sql: null ;;
    description: "DO NOT USE. Internal Targets by Business Controls are not split by sub region. Filter on this field will result no outputs."
  }

  dimension: segment {
    group_label: "Core Dimensions (DO NOT USE)"
    label: "Segment (DO NOT USE)"
    type: string
    sql: null ;;
    description: "DO NOT USE. Internal Targets by Business Controls are not split by segment. Filter on this field will result no outputs."
  }

  #}

  ##################
  #--- MEASURES ---#
  ##################

  #{
  measure: sum_actual_revenue_with_internal_target {
    type:  sum
    sql:  ${actual_revenue} ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    filters: [has_internal_target: "yes"]
    description: "Sum of revenues where an internal target exists for the period and revenue stream."
    drill_fields: [drill_details*]
  }

  measure: sum_actual_revenue_with_bod_target {
    label: "Sum Actual Revenue With BoD Target"
    type:  sum
    sql:  ${actual_revenue} ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    filters: [has_bod_target: "yes"]
    description: "Sum of revenues where a BoD target exists for the period and revenue stream."
    drill_fields: [drill_details*]
  }

  measure: diff_actual_vs_internal_target {
    label: "Diff Actual vs Internal Target"
    type:  number
    value_format_name: usd_0
    sql:  ${sum_actual_revenue} - ${sum_internal_target_revenue} ;;
    description: "Difference between actual revenue and internal target. Positive means over-achieved target."
    drill_fields: [drill_details*]
  }

  measure: diff_actual_vs_bod_target {
    label: "Diff Actual vs BoD Target"
    type:  number
    value_format_name: usd_0
    sql:  ${sum_actual_revenue} - ${sum_bod_target_revenue} ;;
    description: "Difference between actual revenue and internal target. Positive means over-achieved target."
    drill_fields: [drill_details*]
  }

  measure: diff_eom_projected_vs_internal_target {
    label: "Diff EOM Projected vs Internal Target"
    type:  number
    value_format_name: usd_0
    sql:  ${sum_eom_projected_revenue} - ${sum_internal_target_revenue} ;;
    description: "Difference between this month's projected revenue and internal target. Only available for the current month. Positive means over-achieved target."
    drill_fields: [drill_details*]
  }

  measure: diff_eom_projected_vs_bod_target {
    label: "Diff EOM Projected vs BoD Target"
    type:  number
    value_format_name: usd_0
    sql:  ${sum_eom_projected_revenue} - ${sum_bod_target_revenue} ;;
    description: "Difference between this month's projected revenue and BoD target. Only available for the current month. Positive means over-achieved target."
    drill_fields: [drill_details*]
  }

  measure: pct_actual_to_internal_target {
    type: number
    value_format_name: percent_2
    sql: ${sum_actual_revenue} * 1.0 / nullif(${sum_internal_target_revenue}, 0) ;;
    description: "Percent of internal target achieved. Greater than 100% means over-achieved target."
    drill_fields: [drill_details*]
  }

  measure: pct_actual_to_bod_target {
    label: "Pct Actual to BoD Target"
    type: number
    value_format_name: percent_2
    sql: ${sum_actual_revenue} * 1.0 / nullif(${sum_bod_target_revenue}, 0) ;;
    description: "Percent of BoD target achieved. Greater than 100% means over-achieved target."
    drill_fields: [drill_details*]
  }

  measure: pct_eom_projected_to_internal_target {
    label: "Pct EOM Projected to Internal Target"
    type: number
    value_format_name: percent_2
    sql: ${sum_eom_projected_revenue} * 1.0 / nullif(${sum_internal_target_revenue}, 0) ;;
    description: "Percent of this month's projected revenue to internal target. Greater than 100% means over-achieved target."
    drill_fields: [drill_details*]
  }

  measure: pct_eom_projected_to_bod_target {
    label: "Pct EOM Projected to BoD Target"
    type: number
    value_format_name: percent_2
    sql: ${sum_eom_projected_revenue} * 1.0 / nullif(${sum_bod_target_revenue}, 0) ;;
    description: "Percent of this month's projected revenue to BoD target. Greater than 100% means over-achieved target."
    drill_fields: [drill_details*]
  }
  #}

  ############################################
  #---DUMMY MEASURES - FOR DRILL DOWN SETS---#
  ############################################

  #{
  #}

}
