view: fact_ops_deelers_daily {
  sql_table_name:
   -- if dev -- dev_analytics.ops.fact_ops_deelers_daily
   -- if prod -- analytics.ops.fact_ops_deelers_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH_WEBB' ;;
## Created date:05/28/25;;
## Updated date:05/28/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "unique key of the model. Worker ID and month"
  }

  dimension: worker_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.worker_id ;;
    description: "Worker ID of the hris profile"
  }

  dimension: preferred_name {
    group_label: "Worker"
    type: string
    sql: ${TABLE}.preferred_name ;;
    description: "Employee preferred name"
  }

  dimension: work_email {
    group_label: "Worker"
    type: string
    sql: ${TABLE}.work_email ;;
    description: "User work email"
  }

  dimension: department_top_level {
    group_label: "Department"
    type: string
    sql: ${TABLE}.department_top_level ;;
    description: "The top level department in the department hierarchy. Some examples are: R&D, S&M, G&A"
  }

  dimension: ops_department {
    group_label: "Department"
    type: string
    sql: ${TABLE}.ops_department ;;
    description: "The ops department - created using various department tiers alongside Ops context."
  }

  dimension: ops_subteam {
    group_label: "Department"
    type: string
    sql: ${TABLE}.ops_subteam ;;
    description: "The ops subteam - managed manually via a google sheet mapping at the moment."
  }

  dimension: department_tier_2 {
    group_label: "Department"
    type: string
    sql: ${TABLE}.department_tier_2 ;;
    description: "The second department in the department route hierarchy"
  }

  dimension: department_tier_3 {
    group_label: "Department"
    type: string
    sql: ${TABLE}.department_tier_3 ;;
    description: "The third department in the department route hierarchy"
  }

  dimension: department_tier_4 {
    group_label: "Department"
    type: string
    sql: ${TABLE}.department_tier_4 ;;
    description: "The fourth department in the department route hierarchy"
  }

  dimension: division {
    group_label: "Department"
    type: string
    sql: ${TABLE}.division ;;
    description: "Business unit the employee works in"
  }

  dimension: contract_country {
    group_label: "Contract"
    type: string
    sql: ${TABLE}.contract_country ;;
    description: "The contract country"
  }

  dimension: simplified_job_title {
    group_label: "Contract"
    type: string
    sql: ${TABLE}.simplified_job_title ;;
    description: "A simplified version of the job title, i.e. removes any reference to the level or the location of a job title"
  }

  dimension: job_title {
    group_label: "Contract"
    type: string
    sql: ${TABLE}.job_title ;;
    description: "Employment job title"
  }

  dimension: manager_preferred_name {
    group_label: "Manager"
    type: string
    sql: ${TABLE}.manager_preferred_name ;;
    description: "Manager of employee preferred name"
  }

  dimension: manager_work_email {
    group_label: "Manager"
    type: string
    sql: ${TABLE}.manager_work_email ;;
    description: "Manager of user work email"
  }

  dimension: manager_job_title {
    group_label: "Manager"
    type: string
    sql: ${TABLE}.manager_job_title ;;
    description: "Manager of employee job title"
  }

  dimension: manager_simplified_job_title {
    group_label: "Manager"
    type: string
    sql: ${TABLE}.simplified_job_title ;;
    description: "A simplified version of the manager's job title, i.e. removes any reference to the level or the location of a job title"
  }

  dimension_group: base {
    type: time
    timeframes: [
      raw,
      date,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.base_date ;;
    description: "The month that is referring to the worker data"
  }

  dimension: was_active_first_day_of_month {
    group_label: "Activity Flags"
    type: yesno
    sql: ${TABLE}.was_active_first_day_of_month ;;
    description: "Boolean indicating if the worker was active on the first day of the base month."
  }

  dimension: was_active_last_day_of_month {
    group_label: "Activity Flags"
    type: yesno
    sql: ${TABLE}.was_active_last_day_of_month ;;
    description: "Boolean indicating if the worker was active on the last day of the base month."
  }

  dimension: was_active_whole_month {
    group_label: "Activity Flags"
    type: yesno
    sql: ${TABLE}.was_active_whole_month ;;
    description: "Boolean indicating if the worker was active for the whole of the base month."
  }

  dimension: was_hired_this_month {
    group_label: "Activity Flags"
    type: yesno
    sql: ${TABLE}.was_hired_this_month ;;
    description: "Boolean indicating if the worker was hired during for the base month."
  }

  dimension: was_terminated_this_month {
    group_label: "Activity Flags"
    type: yesno
    sql: ${TABLE}.was_terminated_this_month ;;
    description: "Boolean indicating if the worker was terminated during for the base month."
  }

  dimension: was_hired_this_day {
    group_label: "Activity Flags"
    type: yesno
    sql: ${TABLE}.was_hired_this_day ;;
    description: "Boolean indicating if the worker was hired during for the base date."
  }

  dimension: was_terminated_this_day {
    group_label: "Activity Flags"
    type: yesno
    sql: ${TABLE}.was_terminated_this_day ;;
    description: "Boolean indicating if the worker was terminated during for the base date."
  }

  dimension: is_active_end_of_month_or_now {
    group_label: "Activity Flags"
    type: yesno
    sql: ${TABLE}.is_active_end_of_month_or_now ;;
    description: "Boolean indicating if the worker was active at the end of the base month or, for the current month if they are currently active."
  }

  dimension: is_ooo_on_this_date {
    label: "Is OOO on this Date?"
    group_label: "Out of Office"
    type: yesno
    sql: ${TABLE}.is_ooo_on_this_date ;;
    description: "Boolean indicating if the worker was on OOO on this date"
  }

  dimension: is_ooo_start_date {
    label: "Is OOO Start Date?"
    group_label: "Out of Office"
    type: yesno
    sql: ${TABLE}.is_ooo_start_date ;;
    description: "Boolean indicating if the worker started OOO on this date"
  }

  dimension: is_ooo_end_date {
    label: "Is OOO End Date?"
    group_label: "Out of Office"
    type: yesno
    sql: ${TABLE}.is_ooo_end_date ;;
    description: "Boolean indicating if the worker ended OOO on this date"
  }

  dimension: is_ooo_in_between_start_and_end_date {
    label: "Is OOO Date in Between Start & End"
    group_label: "Out of Office"
    type: yesno
    sql: ${TABLE}.is_ooo_in_between_start_and_end_date ;;
    description: "Boolean indicating if the worker OOO date falls within the PTO start & end Date"
  }

  dimension: ooo_duration_type {
    label: "OOO Duration Type"
    group_label: "Out of Office"
    type: string
    sql: ${TABLE}.ooo_duration_type ;;
    description: "Duration of out of office type. Short; less than 6 business days, Medium; less than 21 business days, Long; less than 61 business days, Extended; more than 61 business days"
  }

  dimension: ooo_weeks_out {
    label: "OOO Weeks Out"
    group_label: "Out of Office"
    type: number
    sql: ${TABLE}.ooo_weeks_out ;;
    description: "Number of weeks out for the PTO that was live on this date"
  }

  dimension: cumulative_ooo_days_ytd {
    label: "YTD Cumulative OOO Days"
    group_label: "Out of Office"
    type: number
    sql: ${TABLE}.cumulative_ooo_days_ytd ;;
    description: "Days YTD on OOO for the worker"
  }

  dimension: cumulative_distinct_ooo_instances_ytd {
    label: "YTD Distinct OOO Requests"
    group_label: "Out of Office"
    type: number
    sql: ${TABLE}.cumulative_distinct_ooo_instances_ytd ;;
    description: "Days YTD on OOO for the worker"
  }

  dimension: ooo_instance_day_index {
    hidden: yes
    label: "OOO Request: Running Days OOO"
    group_label: "Out of Office"
    type: number
    sql: ${TABLE}.ooo_instance_day_index ;;
    description: "Days YTD on OOO for the worker"
  }

#}

}
