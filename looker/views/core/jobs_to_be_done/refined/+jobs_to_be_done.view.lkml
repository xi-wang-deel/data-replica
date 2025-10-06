include: "../base/jobs_to_be_done.view.lkml"
view: +jobs_to_be_done {

##################
#---VIEW ADMIN---#
##################

## Owner:'MACIEJ_SZTURO' ;;
## Created date:10/09/2025;;
## Description: This is refined view for jobs_to_be_done.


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

  measure: count_sessions_completed {
    type: count_distinct
    label: "Count Sessions Completed"
    sql: ${unique_key} ;;
    description: "The total count of unique sessions that were successfully completed."
    filters: [is_completed: "yes"]
  }

  measure: count_sessions {
    type: count_distinct
    label: "Count Sessions"
    sql: ${unique_key} ;;
    description: "The total count of all unique sessions initiated, regardless of their completion status."
  }

  measure: pct_sessions_completed {
    type: number
    label: "% Completion Rate"
    sql: ${count_sessions_completed} / nullif(${count_sessions}, 0) ;;
    value_format_name: percent_2
    description: "The percentage of sessions that were completed. Calculated as (Count Sessions Completed / Count Sessions)."
  }

  measure: average_time_to_completion {
    type: average
    label: "AVG time to completion [hh:mm:ss]"
    sql: ${time_seconds_to_completion} / 86400 ;;
    value_format: "[hh]:mm:ss"
    description: "The average duration from the start to the end of a session for completed sessions only. Displayed in HH:MM:SS format."
  }

  measure: median_time_to_completion {
    type: median
    label: "Median time to completion [hh:mm:ss]"
    sql: ${time_seconds_to_completion} / 86400 ;;
    value_format: "[hh]:mm:ss"
    description: "The median duration from the start to the end of a session for completed sessions only. Displayed in HH:MM:SS format."
  }


#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
