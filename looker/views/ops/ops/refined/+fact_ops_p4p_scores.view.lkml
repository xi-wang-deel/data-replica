include: "../base/fact_ops_p4p_scores.view.lkml"
view: +fact_ops_p4p_scores {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Simon Chami ;;
## Created date:08/22/25;;
## Updated date:08/22/25;;
## Description: 'Use this view to monitor and report on the evolution of the P4P KPI values and scores across all OPS teams.';

#}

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
  dimension: employee_name {
    link: {
      label: "Individual Metrics Drill Down"
      url: "https://deel.cloud.looker.com/dashboards/8291?Reporting%20Date%20Month=6%20month&%20Agent%20Email={{ employee_email }}"
    }
  }

  dimension: reporting_month_date {
    type: date
    sql: ${TABLE}.reporting_month ;;
    hidden: yes
    description: "Reporting month as a date, useful for filtering purposes."
  }

  dimension: is_latest_snapshot_for_month {
    type: yesno
    group_label: "2. Score Calculation Information"
    description: "Boolean indicating if the row belongs to the last snapshot taken for the reporting month, useful for Looker reporting."
    sql: ${snapshot_created_date} = current_date() or (${snapshot_created_day_of_month} = 6 and ${reporting_month_date} < (date_trunc('month', current_date()))) ;;
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: sum_total_score {
    label: "Total Score"
    group_label: "Total Score"
    value_format_name: decimal_1
    type: sum
    sql: ${total_score} ;;
  }

  measure: count_total_scores {
    label: "Count Total Scores"
    group_label: "Count Scores"
    type: count
  }

  measure: count_total_positive_scores {
    label: "Count Total Positive Scores"
    group_label: "Count Scores"
    type: count
    filters: [total_score: ">0"]
  }

  measure: count_employees_with_score {
    label: "Count Employees with Scores"
    group_label: "Count Employees"
    type: count_distinct
    sql: ${employee_email} ;;
  }

  measure: count_employees_with_positive_score {
    label: "Count Employees with Positive Scores"
    group_label: "Count Employees"
    type: count_distinct
    sql: ${employee_email} ;;
    filters: [total_score: ">0"]
  }

  measure: positive_score_rate {
    label: "Positive Score Rate"
    group_label: "Count Employees"
    type: number
    value_format_name: percent_2
    sql: ${count_employees_with_positive_score}/${count_employees_with_score} ;;
    description: "Percentage of employees whose scores are positive (greater than zero)."
  }

  measure: avg_total_score {
    label: "Average Total Score"
    group_label: "Total Score"
    type: average
    value_format_name: decimal_1
    sql: ${total_score} ;;
    description: "Average Total Score, considering one record for employee and month."
  }

  measure: median_total_score {
    label: "Median Total Score"
    group_label: "Total Score"
    type: median
    value_format_name: decimal_1
    sql: ${total_score} ;;
    description: "Median Total Score, considering one record for employee and month."
  }

  measure: p20_total_score {
    type: percentile
    percentile: 20
    group_label: "Total Score"
    value_format_name: decimal_1
    sql: ${total_score} ;;
    description: "80th percentile of the Total Score."
  }

  measure: p80_total_score {
    type: percentile
    percentile: 80
    group_label: "Total Score"
    value_format_name: decimal_1
    sql: ${total_score} ;;
    description: "80th percentile of the Total Score."
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

view: +kpi_scores {

#################
#--- MEASURES ---#
#################

#{

  measure: sum_kpi_score {
    label: "KPI Score"
    group_label: "KPI Score"
    type:sum
    value_format_name: decimal_1
    sql: ${kpi_score} ;;
  }

  measure: count_total_kpi_scores {
    label: "Count Total KPI Scores"
    group_label: "Count KPI Scores"
    type: count_distinct
    sql: ${scoring_instance} ;;
  }

  measure: count_positive_kpi_scores {
    label: "Count Positive KPI Scores"
    group_label: "Count KPI Scores"
    type: count_distinct
    sql: ${scoring_instance} ;;
    filters: [kpi_score: ">0"]
  }

  measure: avg_kpi_score {
    label: "Average KPI Score"
    group_label: "KPI Score"
    type: average
    value_format_name: decimal_1
    sql: ${kpi_score} ;;
    description: "Average KPI Score, considering one record for employee and month, for a given KPI."
  }

  measure: median_kpi_score {
    label: "Median KPI Score"
    group_label: "KPI Score"
    type: median
    value_format_name: decimal_1
    sql: ${kpi_score} ;;
    description: "Median KPI Score, considering one record for employee and month, for a given KPI."
  }

  measure: p20_kpi_score {
    type: percentile
    percentile: 20
    group_label: "KPI Score"
    value_format_name: decimal_1
    sql: ${kpi_score} ;;
    description: "20th percentile of the Total Score."
  }

  measure: p80_kpi_score {
    type: percentile
    percentile: 80
    group_label: "KPI Score"
    value_format_name: decimal_1
    sql: ${kpi_score} ;;
    description: "80th percentile of the Total Score."
  }

  measure: sum_kpi_value {
    label: "KPI Value"
    group_label: "KPI Value"
    type: sum
    value_format_name: decimal_2
    sql: ${kpi_value} ;;
  }

  measure: avg_kpi_value {
    label: "Average KPI Value"
    group_label: "KPI Value"
    type: average
    value_format_name: decimal_2
    sql: ${kpi_value} ;;
    description: "Average KPI Value, considering one record for employee and month, for a given KPI."
  }

  measure: median_kpi_value {
    label: "Median KPI Value"
    group_label: "KPI Value"
    type: median
    value_format_name: decimal_2
    sql: ${kpi_value} ;;
    description: "Median KPI Value, considering one record for employee and month, for a given KPI."
  }

  measure: p20_kpi_value {
    type: percentile
    percentile: 20
    group_label: "KPI Value"
    value_format_name: decimal_2
    sql: ${kpi_value} ;;
    description: "20th percentile of the KPI value."
  }

  measure: p80_kpi_value {
    type: percentile
    percentile: 80
    group_label: "KPI Value"
    value_format_name: decimal_2
    sql: ${kpi_value} ;;
    description: "80th percentile of the KPI value."
  }

#}

}
