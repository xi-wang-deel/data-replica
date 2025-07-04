view: dim_deelers_categorization {
  sql_table_name:
   -- if dev -- dev_analytics.data_internal.dim_deelers_categorization
   -- if prod -- analytics.data_internal.dim_deelers_categorization
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARLON_MORO' ;;
## Created date:11/13/24;;
## Updated date:01/16/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: hris_profile_id {
    type: number
    sql: ${TABLE}.hris_profile_id ;;
    description: "The profile id of a worker on Deel HRIS."
  }

  dimension: hris_employment_id {
    type: string
    sql: ${TABLE}.hris_employment_id ;;
    description: "Reference to the hris employment"
  }

  dimension: worker_id {
    type: number
    sql: ${TABLE}.worker_id ;;
    description: "Worker ID of the hris profile"
  }

  dimension: slack_user_id {
    type: string
    sql: ${TABLE}.slack_user_id ;;
    description: "The canonical, organization-wide user ID this row concerns"
  }

  dimension: manager_hris_profile_id {
    type: number
    sql: ${TABLE}.manager_hris_profile_id ;;
    description: "The hris profile id of the worker manager"
  }

  dimension: manager_worker_id {
    type: number
    sql: ${TABLE}.manager_worker_id ;;
    description: "The worker id the worker manager"
  }

  dimension: preferred_first_name {
    type: string
    sql: ${TABLE}.preferred_first_name ;;
    description: "The worker preferred first name"
  }

  dimension: preferred_last_name {
    type: string
    sql: ${TABLE}.preferred_last_name ;;
    description: "The worker preferred last name"
  }

  dimension: preferred_name {
    type: string
    sql: ${TABLE}.preferred_name ;;
    description: "Employee preferred name"
  }

  dimension: work_email {
    type: string
    sql: ${TABLE}.work_email ;;
    description: "User work email"
  }

  dimension_group: start {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year,
      day_of_week,
      day_of_month
    ]
    sql: ${TABLE}.start_date ;;
    description: "Start date of the person linked to the hris profile"
  }

  dimension_group: end {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year,
      day_of_week,
      day_of_month
    ]
    sql: ${TABLE}.end_date ;;
    description: "The end date of a contract"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "The simplified status of a worker. It comprises only the following statuses: Active, terminated and onboarding"
  }

  dimension: department_top_level {
    type: string
    sql: ${TABLE}.department_top_level ;;
    description: ""
  }

  dimension: parent_department {
    type: string
    sql: ${TABLE}.parent_department ;;
    description: ""
  }

  dimension: department {
    type: string
    sql: ${TABLE}.department ;;
    description: "The worker department"
  }

  dimension: ops_department {
    type: string
    sql: ${TABLE}.ops_department ;;
    description: "Ops department of the worker. This is only filled for workers under COGS and reflects the widely recognised ops verticals as defined by the team."
  }

  dimension: finance_department {
    type: string
    sql: ${TABLE}.finance_department ;;
    description: "In what Finance Department the worker belongs to"
  }

  dimension: department_tier_2 {
    type: string
    sql: ${TABLE}.department_tier_2 ;;
    description: "The second department in the department route hierarchy"
  }

  dimension: department_tier_3 {
    type: string
    sql: ${TABLE}.department_tier_3 ;;
    description: "The third department in the department route hierarchy"
  }

  dimension: department_tier_4 {
    type: string
    sql: ${TABLE}.department_tier_4 ;;
    description: "The fourth department in the department route hierarchy"
  }

  dimension: department_tier_5 {
    type: string
    sql: ${TABLE}.department_tier_5 ;;
    description: "The fifth department in the department route hierarchy"
  }

  dimension: department_tier_6 {
    type: string
    sql: ${TABLE}.department_tier_6 ;;
    description: "The sixth department in the department route hierarchy"
  }

  dimension: department_route {
    type: string
    sql: ${TABLE}.department_route ;;
    description: ""
  }

  dimension: team_name {
    type: string
    sql: ${TABLE}.team_name ;;
    description: "The worker team"
  }

  dimension: manager_preferred_name {
    type: string
    sql: ${TABLE}.manager_preferred_name ;;
    description: "The preferred name of the worker manager"
  }

  dimension: manager_work_email {
    type: string
    sql: ${TABLE}.manager_work_email ;;
    description: "The work email of the worker manager"
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: "Employment job title"
  }

  dimension: timezone {
    type: string
    sql: ${TABLE}.timezone ;;
    description: "Selected timezone of user"
  }

  dimension: acquired_org {
    type: string
    sql: ${TABLE}.acquired_org ;;
    description: "It identifies the company that Deel bought and the contract originally refers to"
  }

  dimension: region {
    type: string
    sql: ${TABLE}.region ;;
    description: "The region in the world where the worker is assigned"
  }

  dimension: residence_country {
    type: string
    sql: ${TABLE}.residence_country ;;
    description: ""
  }

  dimension: tenure_category {
    type: string
    sql: ${TABLE}.tenure_category ;;
    description: ""
  }

  dimension: count_direct_reports {
    type: number
    sql: ${TABLE}.count_direct_reports ;;
    description: "The number of direct reports a manager has"
  }

  dimension: is_on_pto_now {
    type: yesno
    sql: ${TABLE}.is_on_pto_now ;;
    description: "Boolean indicating if worker is on PTO now"
  }

  dimension: is_worker_active {
    type: yesno
    sql: ${TABLE}.is_worker_active ;;
    description: "Boolean indicating if the worker is active. Checks if they have already started and didn't terminate yet."
  }

  dimension: is_manager {
    type: yesno
    sql: ${TABLE}.is_manager ;;
    description: "Boolean showing if the worker is a manager"
  }

  dimension: manager_route {
    type: string
    sql: ${TABLE}.manager_route ;;
    description: ""
  }

  dimension: manager_email_route {
    type: string
    sql: ${TABLE}.manager_email_route ;;
    description: ""
  }

#}

}
