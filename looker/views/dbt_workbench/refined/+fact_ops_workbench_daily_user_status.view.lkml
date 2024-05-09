include: "/looker/views/dbt_workbench/base/fact_ops_workbench_daily_user_status.view.lkml"

view: +fact_ops_workbench_daily_user_status {

##################
#---VIEW ADMIN---#
##################

## Owner: Bohdan Karasov
## Created date: 2024-04-26
## Updated date: 2024-04-26
## Description: This view stores information about WorkBench users online/offline status daily activity and duration.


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
  measure: sum_online_duration_seconds {
    type: sum
    sql: ${online_duration_seconds};;
    drill_fields: [drill_details*]
    description: "Sum of online duration in seconds"
    value_format_name: decimal_2
  }

  measure: sum_online_duration_minutes {
    type: sum
    sql: ${online_duration_minutes};;
    drill_fields: [drill_details*]
    description: "Sum of online duration in minutes"
    value_format_name: decimal_2
  }

  measure: sum_online_duration_hours {
    type: sum
    sql: ${online_duration_hours};;
    drill_fields: [drill_details*]
    description: "Sum of online duration in hours"
    value_format_name: decimal_2
  }

  measure: sum_offline_duration_seconds {
    type: sum
    sql: ${offline_duration_seconds};;
    drill_fields: [drill_details*]
    description: "Sum of offline duration in seconds"
    value_format_name: decimal_2
  }

  measure: sum_offline_duration_minutes {
    type: sum
    sql: ${offline_duration_minutes};;
    drill_fields: [drill_details*]
    description: "Sum of offline duration in minutes"
    value_format_name: decimal_2
  }

  measure: sum_offline_duration_hours {
    type: sum
    sql: ${offline_duration_hours};;
    drill_fields: [drill_details*]
    description: "Sum of offline duration in hours"
    value_format_name: decimal_2
  }

  measure: average_online_duration_seconds {
    type: average
    sql: ${online_duration_seconds};;
    drill_fields: [drill_details*]
    description: "Sum of online duration in seconds"
    value_format_name: decimal_2
  }

  measure: average_online_duration_minutes {
    type: average
    sql: ${online_duration_minutes};;
    drill_fields: [drill_details*]
    description: "Sum of online duration in minutes"
    value_format_name: decimal_2
  }

  measure: average_online_duration_hours {
    type: average
    sql: ${online_duration_hours};;
    drill_fields: [drill_details*]
    description: "Sum of online duration in hours"
    value_format_name: decimal_2
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
