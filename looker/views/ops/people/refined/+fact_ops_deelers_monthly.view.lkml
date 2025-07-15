include: "../base/fact_ops_deelers_monthly.view.lkml"
view: +fact_ops_deelers_monthly {
##################
#---VIEW ADMIN---#
##################

## Owner: Hannah Webb
## Created date: 2025-05-27
## Updated date: 2025-05-27


##################
#---PARAMETERS---#
##################

#{ -- this enables to expand/collapse the code inside
#}

############
#---SETS---#
############

#{
set: worker_details {
  fields: [
    worker_id,
    work_email,
    ops_department,
    simplified_job_title,
    contract_country
  ]
}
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
measure: count_workers {
  label: "Count All Workers Active at all in month"
  group_label: "Count"
  group_item_label: "All Workers Active at some point in the Month"
  sql: ${worker_id} ;;
  type: count_distinct
  description: "Count number of distinct workers active in a month"
  drill_fields: [worker_details*]
}

measure: count_active_workers_on_first_day_of_month {
  label: "Count Workers Active on the first day of the month"
  group_label: "Count"
  group_item_label: "Workers Active First Day of Month"
  sql: ${worker_id} ;;
  type: count_distinct
  filters: [was_active_first_day_of_month: "yes"]
  description: "Count number of distinct workers active on the first day of this month"
  drill_fields: [worker_details*]
}

measure: count_terminated_workers {
  label: "Count Workers Terminated this month"
  group_label: "Hires and Terminations"
  group_item_label: "Workers Terminated this Month"
  sql: ${worker_id} ;;
  type: count_distinct
  filters: [was_terminated_this_month: "yes"]
  description: "Count number of distinct workers active on the last day of this month"
  drill_fields: [worker_details*]
}

measure: count_hired_workers {
  label: "Count Workers Terminated this month"
  group_label: "Hires and Terminations"
  group_item_label: "Workers Hired this Month"
  sql: ${worker_id} ;;
  type: count_distinct
  filters: [was_hired_this_month: "yes"]
  description: "Count number of distinct workers active on the last day of this month"
  drill_fields: [worker_details*]
}

measure: count_active_workers_on_last_day_of_month_or_now {
  label: "Count Workers Active EOM or Now"
  group_label: "Count"
  group_item_label: "Workers Active EOM or month"
  sql: ${worker_id} ;;
  type: count_distinct
  filters: [is_active_end_of_month_or_now: "yes"]
  description: "Count number of distinct workers active on the last day of this month or, for the current month, now."
  drill_fields: [worker_details*]
}
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
