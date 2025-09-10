view: fact_ops_p4p_scores {
  sql_table_name: 
   -- if dev -- dev_analytics.ops.fact_ops_p4p_scores_incremental
   -- if prod -- analytics.ops.fact_ops_p4p_scores_incremental
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'SIMON_CHAMI' ;;
## Created date:09/05/25;;
## Updated date:09/05/25;;
## Description: 'Use this view to monitor and report on the evolution of the P4P KPI values and scores across all OPS teams.';

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: employee_email {
    type: string
    group_label: "1. Employee Information"
    sql: ${TABLE}.employee_email ;;
    description: "Task assignee user email."
  }

  dimension: employee_name {
    type: string
    group_label: "1. Employee Information"
    sql: ${TABLE}.employee_name ;;
    description: "Name of the employee the metrics correspond to."
  }
  
  dimension: reference_date {
    type: date
    group_label: "2. Score Calculation Information"
    sql: ${TABLE}.reference_date ;;
    description: "Reference date of the snapshot, representing the day up until when the metrics are calculated."
  }

  dimension: reporting_month {
    type: date_month
    group_label: "2. Score Calculation Information"
    sql: ${TABLE}.reporting_month ;;
    description: "Reporting month corresponding to the metrics."
  }

  dimension: manager_name {
    type: string
    group_label: "1. Employee Information"
    sql: ${TABLE}.manager_name ;;
    description: "Name of the manager."
  }

  dimension: manager_route {
    type: string
    group_label: "1. Employee Information"
    sql: ${TABLE}.manager_route ;;
    description: "The hierarchy structure of the managers. It brings the name of every manager beginning from the direct manager all the way up to the CEO."
  }

  dimension_group: snapshot_created {
    type: time
    group_label: "2. Score Calculation Information"
    timeframes: [
      date,
      day_of_month
    ]
    sql: ${TABLE}.snapshot_date ;;
    description: "Date when the snapshot was taken."
  }
  dimension: subteam {
    type: string
    group_label: "1. Employee Information"
    sql: ${TABLE}.subteam ;;
    description: "The subteam the employee belongs to."
  }

  dimension: team {
    type: string
    group_label: "1. Employee Information"
    sql: ${TABLE}.team ;;
    description: "The team the employee belongs to."
  }

  dimension: team_route {
    type: string
    group_label: "1. Employee Information"
    sql: ${TABLE}.team_route ;;
    description: "The hierarchy structure of the team. Each entry in the team route is called tier, that can go to 1 to 6 tiers."
  }

  dimension: total_score {
    type: number
    group_label: "1. Employee Information"
    value_format_name: decimal_0
    sql: ${TABLE}.total_score ;;
    description: "Total performance score for the employee and month, calculated from all the applicable individual KPIs for the performance period."
  }

  dimension: kpi_scores {
    type: string
    hidden: yes
    sql: ${TABLE}.kpi_scores ;;
    description: "Array-object containing all the KPIs and scores that contributed to the total score."
  }

  dimension: snapshot_key {
    type: string
    group_label: "2. Score Calculation Information"
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.snapshot_key ;;
    description: "Unique key used for the incremental model, combining the parent model's unique key and a snapshot date."
  }

  #}
}

view: kpi_scores {
  view_label: "Individual KPI Scores"

  dimension: kpi_id {
    type: string
    group_label: "1. KPI Parameters and config"
    sql: ${TABLE}.value:kpi_id::string ;;
    description: "ID of the KPI, without taking into consideration the way it will be used to calculate the score (for example, number of ZD tickets solved)."
  }

  dimension: kpi_category {
    type: string
    group_label: "1. KPI Parameters and config"
    sql: ${TABLE}.value:kpi_category::string ;;
    description: "Indicates the category of the KPI (Productivity, Speed or Quality)."
  }

  dimension: kpi_description {
    type: string
    group_label: "1. KPI Parameters and config"
    sql: ${TABLE}.value:kpi_description::string ;;
    description: "Description of the KPI."
  }

  dimension: kpi_name {
    type: string
    group_label: "1. KPI Parameters and config"
    sql: ${TABLE}.value:kpi_name::string ;;
    description: "Name of the KPI."
  }

  dimension: kpi_source {
    type: string
    group_label: "1. KPI Parameters and config"
    sql: ${TABLE}.value:kpi_source::string ;;
    description: "Source/tool of the KPI."
  }

  dimension: kpi_unit_type {
    type: string
    group_label: "1. KPI Parameters and config"
    sql: ${TABLE}.value:kpi_unit_type::string ;;
    description: "Unit type of the KPI (e.g., 'number', 'percentage')."
  }

  dimension: scoring_weight {
    type: number
    group_label: "1. KPI Parameters and config"
    value_format_name: percent_0
    sql: ${TABLE}.value:scoring_weight ;;
    description: "Weight of the given KPI on the final score for a given performance cycle."
  }

  dimension: kpi_strategy {
    type: string
    group_label: "1. KPI Parameters and config"
    sql: ${TABLE}.value:kpi_strategy::string ;;
    description: "Strategy for the KPI value (either increase or decrease)."
  }

  dimension: threshold_type {
    type: string
    group_label: "1. KPI Parameters and config"
    sql: ${TABLE}.value:threshold_type::string ;;
    description: "Type of threshold used for the KPI, either Fixed or Percentile."
  }

  dimension: high_threshold {
    type: number
    group_label: "1. KPI Parameters and config"
    value_format_name: decimal_2
    sql: ${TABLE}.value:high_threshold ;;
    description: "High threshold to be used in the calculation of the score."
  }

  dimension: high_threshold_dynamic {
    type: number
    group_label: "1. KPI Parameters and config"
    value_format_name: decimal_2
    sql: ${TABLE}.value:high_threshold_dynamic ;;
    description: "Final dynamic high threshold to be used in the calculation of the score. If the threshold type is fixed, it will be the same as the high threshold, whereas for percentile thresholds it returns the percentile value."
  }

  dimension: kpi_value {
    type: number
    group_label: "2. KPI Value and Score"
    value_format_name: decimal_2
    sql: ${TABLE}.value:kpi_value ;;
    description: "Value of the KPI."
  }

  dimension: low_threshold {
    type: number
    group_label: "1. KPI Parameters and config"
    value_format_name: decimal_2
    sql: ${TABLE}.value:low_threshold ;;
    description: "Low threshold to be used in the calculation of the score."
  }

  dimension: low_threshold_dynamic {
    type: number
    group_label: "1. KPI Parameters and config"
    value_format_name: decimal_2
    sql: ${TABLE}.value:low_threshold_dynamic ;;
    description: "Final dynamic low threshold to be used in the calculation of the score. If the threshold type is fixed, it will be the same as the low threshold, whereas for percentile thresholds it returns the percentile value."
  }

  dimension: kpi_score {
    type: number
    group_label: "2. KPI Value and Score"
    value_format_name: decimal_0
    sql: ${TABLE}.value:kpi_score ;;
    description: "Calculated weighted performance score of the KPI, based on the applicable thresholds for the person's team and performance period."
  }

  dimension: scoring_instance {
    type: string
    primary_key: yes
    sql: ${TABLE}.value:scoring_instance ;;
    description: "Unique key representing an individual KPI score for a given employee and month."
    hidden: yes
  }
}



