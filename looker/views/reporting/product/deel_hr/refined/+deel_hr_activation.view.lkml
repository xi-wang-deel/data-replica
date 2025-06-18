include: "../base/deel_hr_activation.view.lkml"

view: +deel_hr_activation {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO RABAJOLI' ;;
## Created date:12/04/24;;
## Updated date:12/04/24;;
## Description:'';;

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
  dimension_group: signup_to_setup {
    type: duration
    group_label: "2) Duration dimensions"
    label: "Org creation to Setup moment"
    intervals: [day, week, month]
    sql_start: ${org_creation_date} ;;
    sql_end: ${setup_date_date} ;;
  }

  dimension_group: signup_to_aha {
    type: duration
    group_label: "2) Duration dimensions"
    label: "Org creation to AHA moment"
    intervals: [day, week, month]
    sql_start: ${org_creation_date} ;;
    sql_end: ${aha_date_date} ;;
  }

  dimension_group: signup_to_habit {
    type: duration
    group_label: "2) Duration dimensions"
    label: "Org creation to Habit moment"
    intervals: [day, week, month]
    sql_start: ${org_creation_date} ;;
    sql_end: ${habit_date_date} ;;
  }

  dimension_group: signup_to_first_timeoff_policy_assigned {
    type: duration
    group_label: "2) Duration dimensions"
    label: "Org creation to first Time Off Policy assigned"
    intervals: [day, week, month]
    sql_start: ${org_creation_date} ;;
    sql_end: ${first_time_off_policy_assigned_date} ;;
  }

  dimension_group: setup_to_aha {
    type: duration
    group_label: "2) Duration dimensions"
    label: "Setup to AHA moment"
    intervals: [day, week, month]
    sql_start: ${setup_date_date} ;;
    sql_end: ${aha_date_date} ;;
  }

  dimension_group: setup_to_habit {
    type: duration
    group_label: "2) Duration dimensions"
    label: "Setup to Habit moment"
    intervals: [day, week, month]
    sql_start: ${setup_date_date} ;;
    sql_end: ${habit_date_date} ;;
  }

  dimension_group: aha_to_habit {
    type: duration
    group_label: "2) Duration dimensions"
    label: "AHA to Habit moment"
    intervals: [day, week, month]
    sql_start: ${aha_date_date} ;;
    sql_end: ${habit_date_date} ;;
  }

  dimension: percentage_workers_on_deel_bucket {
    group_label: "3) Org Data"
    description: "Percentage of workers on Deel, binned by intervals of 20%"
    case: {
      when: {
        sql: ${percentage_workers_on_deel} <= 0.2;;
        label: "<=20%"
      }
      when: {
        sql: ${percentage_workers_on_deel} > 0.2 AND ${percentage_workers_on_deel} <= 0.4;;
        label: "20-40%"
      }
      when: {
        sql: ${percentage_workers_on_deel} > 0.4 AND ${percentage_workers_on_deel} <= 0.6;;
        label: "40-60%"
      }
      when: {
        sql: ${percentage_workers_on_deel} > 0.6 AND ${percentage_workers_on_deel} <= 0.8;;
        label: "60-80%"
      }
      when: {
        sql: ${percentage_workers_on_deel} > 0.8;;
        label: ">80%"
      }
      else:"Unknown"
    }
  }

#{



#}

#################
#--- MEASURES ---#
#################
  measure: count_orgs_reached_setup {
    group_label: "Counts"
    description: "Number of organizations that reached the setup moment (uploaded most or all workforce to Deel HR)"
    type: count_distinct
    sql: case when ${setup_date_date} is not null then ${organization_id} else null end ;;
  }

  measure: count_orgs_reached_aha {
    group_label: "Counts"
    description: "Number of organizations that reached the AHA moment (org approved it's first time off request)"
    type: count_distinct
    sql: case when ${aha_date_date} is not null then ${organization_id} else null end ;;
  }

  measure: count_orgs_reached_habit {
    group_label: "Counts"
    description: "Number of organizations that reached the HABIT moment (org performed 5 Deel HR actions in 30d window"
    type: count_distinct
    sql: case when ${habit_date_date} is not null then ${organization_id} else null end ;;
  }

  measure: average_days_signup_to_setup {
    group_label: "Average Days to X"
    description: "Average number of days to reach the setup moment from signup moment"
    type: average
    value_format_name: decimal_0
    sql: ${days_signup_to_setup} ;;
  }

  measure: median_days_signup_to_setup {
    group_label: "Median Days to X"
    description: "Median number of days to reach the setup moment from signup moment"
    type: median
    sql: ${days_signup_to_setup} ;;
  }

  measure: average_days_signup_to_aha {
    group_label: "Average Days to X"
    description: "Average number of days to reach the AHA moment from signup moment"
    type: average
    value_format_name: decimal_0
    sql: ${days_signup_to_aha} ;;
  }

  measure: median_days_signup_to_aha {
    group_label: "Median Days to X"
    description: "Median number of days to reach the AHA moment from signup moment"
    type: median
    sql: ${days_signup_to_aha} ;;
  }

  measure: average_days_signup_to_habit {
    group_label: "Average Days to X"
    description: "Average number of days to reach the HABIT moment from signup moment"
    type: average
    value_format_name: decimal_0
    sql: ${days_signup_to_habit} ;;
  }

  measure: median_days_signup_to_habit {
    group_label: "Median Days to X"
    description: "Median number of days to reach the HABIT moment from signup moment"
    type: median
    sql: ${days_signup_to_habit} ;;
  }

  measure: average_days_setup_to_aha {
    group_label: "Average Days to X"
    description: "Average number of days to reach the AHA moment from setup moment"
    type: average
    value_format_name: decimal_0
    sql: ${days_setup_to_aha} ;;
  }

  measure: median_days_setup_to_aha {
    group_label: "Median Days to X"
    description: "Median number of days to reach the AHA moment from setup moment"
    type: median
    sql: ${days_setup_to_aha} ;;
  }

  measure: average_days_setup_to_habit {
    group_label: "Average Days to X"
    description: "Average number of days to reach the Habit moment from setup moment"
    type: average
    value_format_name: decimal_0
    sql: ${days_setup_to_habit} ;;
  }

  measure: median_days_setup_to_habit {
    group_label: "Median Days to X"
    description: "Median number of days to reach the Habit moment from setup moment"
    type: median
    sql: ${days_setup_to_habit} ;;
  }

  measure: average_days_aha_to_habit {
    group_label: "Average Days to X"
    description: "Average number of days to reach the Habit moment from AHA moment"
    type: average
    value_format_name: decimal_0
    sql: ${days_aha_to_habit} ;;
  }

  measure: median_days_aha_to_habit {
    group_label: "Median Days to X"
    description: "Median number of days to reach the Habit moment from AHA moment"
    type: median
    sql: ${days_aha_to_habit} ;;
  }

  measure: average_days_signup_to_first_timeoff_policy_assigned {
    group_label: "Average Days to X"
    description: "Average number of days to reach the first timeoff policy assignment from signup moment"
    type: average
    value_format_name: decimal_0
    sql: ${days_signup_to_first_timeoff_policy_assigned} ;;
  }

  measure: median_days_signup_to_first_timeoff_policy_assigned {
    group_label: "Median Days to X"
    description: "Median number of days to reach the first timeoff policy assignment from signup moment"
    type: median
    sql: ${days_signup_to_first_timeoff_policy_assigned} ;;
  }

#{

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
