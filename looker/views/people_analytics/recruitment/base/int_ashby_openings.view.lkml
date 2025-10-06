view: int_ashby_openings {
  sql_table_name:
   -- if dev -- dev_people_analytics.dbt_int_recruiting.int_ashby_openings
   -- if prod -- people_analytics.dbt_int_recruiting.int_ashby_openings
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARLON_MORO' ;;
## Created date:08/27/25;;
## Updated date:08/27/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: opening_id {
    type: string
    sql: ${TABLE}.opening_id ;;
    primary_key: yes
    description: "The ID of the opening"
  }

  dimension: job_id {
    type: string
    sql: ${TABLE}.job_id ;;
    description: "The unique identifier for the specific job profile or role."
  }

  dimension: identifier {
    type: string
    sql: ${TABLE}.identifier ;;
    description: "A human-readable, unique identifier for the job."
  }

  dimension: worker_id {
    type: number
    sql: ${TABLE}.worker_id ;;
    description: "Worker ID of the Worker"
  }

  dimension: description {
    type: string
    sql: ${TABLE}.description ;;
    description: "The full description of the job opening."
  }

  dimension: opening_state {
    type: string
    sql: ${TABLE}.opening_state ;;
    description: "The state of the opening related to the opening history id"
  }

  dimension: close_reason_text {
    type: string
    sql: ${TABLE}.close_reason_text ;;
    description: "The reason why the job was closed"
  }

  dimension: is_backfill {
    type: string
    sql: ${TABLE}.is_backfill ;;
    description: "A boolean indicating if the opening is a backfill for an existing role."
  }

  dimension: backfill_name {
    type: string
    sql: ${TABLE}.backfill_name ;;
    description: "The name of the employee being backfilled, if applicable."
  }

  dimension: priority {
    type: string
    sql: ${TABLE}.priority ;;
    description: "The priority level assigned to the job opening."
  }

  dimension_group: opening_created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.opening_created_at ;;
    description: "Timestamp when the opening was created"
  }

  dimension_group: opening_updated_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.opening_updated_at ;;
    description: "Timestamp when the opening was updated"
  }

  dimension_group: opened_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.opened_at ;;
    description: "Timestamp when the opening was opened"
  }

  dimension_group: closed_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.closed_at ;;
    description: "Timestamp when the opening was closed"
  }

  dimension: is_archived {
    type: yesno
    sql: ${TABLE}.is_archived ;;
    description: "A boolean indicating if the job opening has been archived."
  }

  dimension: is_job_confidential {
    type: yesno
    sql: ${TABLE}.is_job_confidential ;;
    description: "A boolean indicating if the job opening is confidential."
  }

  dimension: team_name {
    type: string
    sql: ${TABLE}.team_name ;;
    description: "The name of the team to which the job opening belongs."
  }

  dimension: team_route {
    type: string
    sql: ${TABLE}.team_route ;;
    description: "The hierarchy structure of the teams. It brings the name of every team and its parents until the top level"
  }

  dimension: team_top_level {
    type: string
    sql: ${TABLE}.team_top_level ;;
    description: "The team on the top of the hierarchy route"
  }

  dimension: hc_planning_group {
    type: string
    sql: ${TABLE}.hc_planning_group ;;
    description: "The group used for headcount planning purposes."
  }

  dimension: org {
    type: string
    sql: ${TABLE}.org ;;
    description: "The organizational unit or group."
  }

  dimension: sub_team {
    type: string
    sql: ${TABLE}.sub_team ;;
    description: "The sub-team or specific group within a larger team."
  }

  dimension: standardized_job_title {
    type: string
    sql: ${TABLE}.standardized_job_title ;;
    description: "The standardized job title for the opening."
  }

  dimension: hc_type {
    type: string
    sql: ${TABLE}.hc_type ;;
    description: "The headcount type associated with the opening."
  }

  dimension: prm_pim_family {
    type: string
    sql: ${TABLE}.prm_pim_family ;;
    description: "The family or group of PRM/PIM roles."
  }

  dimension: sales_product_line {
    type: string
    sql: ${TABLE}.sales_product_line ;;
    description: "The sales product line relevant to the opening."
  }

  dimension: sales_region {
    type: string
    sql: ${TABLE}.sales_region ;;
    description: "The sales region for the opening."
  }

  dimension: sales_sub_region {
    type: string
    sql: ${TABLE}.sales_sub_region ;;
    description: "The specific sales sub-region for the opening."
  }

  dimension: sales_segment {
    type: string
    sql: ${TABLE}.sales_segment ;;
    description: "The sales segment for the opening."
  }

  dimension: target_hire_month {
    type: string
    sql: ${TABLE}.target_hire_month ;;
    description: "The target month for filling the position."
  }

  dimension_group: target_hire_date {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.target_hire_date ;;
    description: "The target date for hiring a candidate."
  }

  dimension_group: target_start_date {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.target_start_date ;;
    description: "The target start date for the new hire."
  }


  dimension: cf_target_start_date {
    type: string
    sql: ${TABLE}.cf_target_start_date ;;
    description: "A custom field for the target start date."
  }

  dimension: custom_field_target_hire_date {
    type: string
    sql: ${TABLE}.custom_field_target_hire_date ;;
    description: "A custom field for the target hire date."
  }

  dimension: number_of_hired_candidates {
    type: number
    sql: ${TABLE}.number_of_hired_candidates ;;
    description: "The total count of candidates who have been hired for this opening."
  }

  dimension: number_of_active_candidates {
    type: number
    sql: ${TABLE}.number_of_active_candidates ;;
    description: "The count of candidates currently in an active stage."
  }

  dimension: number_of_archived_candidates {
    type: number
    sql: ${TABLE}.number_of_archived_candidates ;;
    description: "The count of candidates who have been archived for this opening."
  }

  dimension: number_of_lead_candidates {
    type: number
    sql: ${TABLE}.number_of_lead_candidates ;;
    description: "The count of candidates in the 'lead' stage."
  }

  dimension: number_of_preinterviewscreen_candidates {
    type: number
    sql: ${TABLE}.number_of_preinterviewscreen_candidates ;;
    description: "The count of candidates in the pre-interview screen stage."
  }

  dimension: number_of_offer_candidates {
    type: number
    sql: ${TABLE}.number_of_offer_candidates ;;
    description: "The count of candidates who have received an offer."
  }

  dimension: total_number_of_candidates {
    type: number
    sql: ${TABLE}.total_number_of_candidates ;;
    description: "The total number of candidates associated with the opening."
  }

  dimension: finance_department {
    type: string
    sql: ${TABLE}.finance_department ;;
    description: "The finance department associated with the opening."
  }

  dimension: country_tier {
    type: string
    sql: ${TABLE}.country_tier ;;
    description: "The tier classification of the country for this opening."
  }

  dimension: prm_pim_country {
    type: string
    sql: ${TABLE}.prm_pim_country ;;
    description: "The specific country for the PRM/PIM opening."
  }

  dimension: hired_worker {
    type: string
    sql: ${TABLE}.hired_worker ;;
    description: "The worker's full name."
  }

  dimension: hired_worker_email {
    type: string
    sql: ${TABLE}.hired_worker_email ;;
    description: "The worker's work email address."
  }

  dimension: author_name {
    type: string
    sql: ${TABLE}.author_name ;;
    description: "The name of the person who created or authored the record"
  }

  dimension: author_global_role {
    type: string
    sql: ${TABLE}.author_global_role ;;
    description: "The role of the person who created or authored the record, e.g. INTERVIEWER, ORGANIZATION_ADMIN"
  }

  dimension: department_head {
    type: string
    sql: ${TABLE}.department_head ;;
    description: "The name of the department head for this opening."
  }

  dimension: director {
    type: string
    sql: ${TABLE}.director ;;
    description: "The name of the director associated with the opening."
  }

  dimension: cf_hiring_manager {
    type: string
    sql: ${TABLE}.cf_hiring_manager ;;
    description: "A custom field for the name of the hiring manager."
  }

  dimension: hiring_manager {
    type: string
    sql: ${TABLE}.hiring_manager ;;
    description: "The name of the hiring manager for the opening."
  }

  dimension: hiring_manager_email {
    type: string
    sql: ${TABLE}.hiring_manager_email ;;
    description: "The email address of the hiring manager."
  }

  dimension: recruiter {
    type: string
    sql: ${TABLE}.recruiter ;;
    description: "The name of the recruiter assigned to the opening."
  }

  dimension: sourcer {
    type: string
    sql: ${TABLE}.sourcer ;;
    description: "The name of the sourcer assigned to the opening."
  }

  dimension: recruiting_coordinator {
    type: string
    sql: ${TABLE}.recruiting_coordinator ;;
    description: "The name of the recruiting coordinator for the opening."
  }

  dimension: manager_preferred_name {
    type: string
    sql: ${TABLE}.manager_preferred_name ;;
    description: "The preferred name of the worker's manager."
  }

  dimension: manager_worker_id {
    type: number
    sql: ${TABLE}.manager_worker_id ;;
    description: "The worker ID of the worker's manager."
  }

  dimension: change_history {
    type: string
    sql: ${TABLE}.change_history ;;
    description: "A record of all changes made to the opening."
  }

  dimension: change_date {
    type: string
    sql: ${TABLE}.change_date ;;
    description: "The date of a specific change recorded in the change history."
  }

  dimension: was_found_in_hris {
    type: yesno
    sql: ${TABLE}.was_found_in_hris ;;
    description: "Boolean indicating if the hired worker was found in Deel HRIS table."
  }

  dimension: is_backfill_active {
    type: yesno
    sql: ${TABLE}.is_backfill_active ;;
    description: "Boolean indicating if the worker being backfilled is still active."
  }

#}

}
