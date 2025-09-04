view: im_headcount {
  sql_table_name: 
   -- if dev -- dev_people_analytics.information_mart.im_headcount
   -- if prod -- people_analytics.information_mart.im_headcount
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'LUCAS_MANZATTO' ;;
## Created date:09/03/25;;
## Updated date:09/03/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: opening_id {
    type: string
    sql: ${TABLE}.opening_id ;;
    description: "The ID of the opening"
  }

  dimension: identifier {
    type: string
    sql: ${TABLE}.identifier ;;
    description: "A human-readable, unique identifier for the job."
  }

  dimension: opening_state {
    type: string
    sql: ${TABLE}.opening_state ;;
    description: "The state of the opening related to the opening history id"
  }

  dimension: resolved_department_route {
    type: string
    sql: ${TABLE}.resolved_department_route ;;
    description: "Department route resolved by cascading logic from ATS, HRIS, and manager/department head matching."
  }

  dimension: resolution_method {
    type: string
    sql: ${TABLE}.resolution_method ;;
    description: "Method used to resolve the department route (e.g., ATS Request Number, Hired Worker Email, etc)."
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: "Job Title"
  }

  dimension: hc_type {
    type: string
    sql: ${TABLE}.hc_type ;;
    description: "The headcount type associated with the opening."
  }

  dimension: team_name {
    type: string
    sql: ${TABLE}.team_name ;;
    description: "The name of the team to which the job opening belongs."
  }

  dimension: opening_finance_dept {
    type: string
    sql: ${TABLE}.opening_finance_dept ;;
    description: "The finance department associated with the opening."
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

  dimension_group: target_start {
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

  dimension: is_backfill {
    type: string
    sql: ${TABLE}.is_backfill ;;
    description: "A boolean indicating if the opening is a backfill for an existing role."
  }

  dimension: opening_backfill_name {
    type: string
    sql: ${TABLE}.opening_backfill_name ;;
    description: "The name of the employee being backfilled, if applicable."
  }

  dimension: backfilled_person_found {
    type: string
    sql: ${TABLE}.backfilled_person_found ;;
    description: "Name of the person being backfilled, if found in HRIS."
  }

  dimension: backfilled_person_status {
    type: string
    sql: ${TABLE}.backfilled_person_status ;;
    description: "Status of the person being backfilled."
  }

  dimension_group: backfilled_termination {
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
    sql: ${TABLE}.backfilled_termination_date ;;
    description: "Termination date of the person being backfilled."
  }

  dimension_group: backfilled_last_work {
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
    sql: ${TABLE}.backfilled_last_work_date ;;
    description: "Last date of work for the person being backfilled."
  }

  dimension: backfill_validation {
    type: string
    sql: ${TABLE}.backfill_validation ;;
    description: "Validation status for the backfill (e.g., N/A, Pending Fill, Not Found, Still Active, Backfill Terminated)."
  }

  dimension: date_overlap_check {
    type: string
    sql: ${TABLE}.date_overlap_check ;;
    description: "Indicates if there is a timing overlap between the new hire and the backfilled person's last date of work."
  }

  dimension: hiring_manager {
    type: string
    sql: ${TABLE}.hiring_manager ;;
    description: "Name of the hiring manager."
  }

  dimension: hiring_manager_email {
    type: string
    sql: ${TABLE}.hiring_manager_email ;;
    description: "The email address of the hiring manager."
  }

  dimension: department_head {
    type: string
    sql: ${TABLE}.department_head ;;
    description: "The Head of the department"
  }

  dimension: recruiter {
    type: string
    sql: ${TABLE}.recruiter ;;
    description: "The name of the recruiter assigned to the opening."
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

  dimension: jira_key {
    type: string
    sql: ${TABLE}.jira_key ;;
    description: "The key of the request"
  }

  dimension: request_status {
    type: string
    sql: ${TABLE}.request_status ;;
    description: "Current status of the Jira ticket."
  }


  dimension_group: request_created {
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
    sql: ${TABLE}.request_created_date ;;
    description: "Creation timestamp of the Jira ticket."
  }

  dimension_group: request_resolved {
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
    sql: ${TABLE}.request_resolved_date ;;
    description: "Resolution timestamp of the ticket."
  }

  dimension: request_resolution_days {
    type: number
    sql: ${TABLE}.request_resolution_days ;;
    description: "The amount of days passed between the creation and resolution of the request"
  }

  dimension: change_type {
    type: string
    sql: ${TABLE}.change_type ;;
    description: "Describes the nature of the headcount change request."
  }

  dimension: request_backfill_type {
    type: string
    sql: ${TABLE}.request_backfill_type ;;
    description: "Indicates the type of backfill, if applicable."
  }

  dimension: request_backfill_for {
    type: string
    sql: ${TABLE}.request_backfill_for ;;
    description: "The worker's full name."
  }

  dimension: requested_job_title {
    type: string
    sql: ${TABLE}.requested_job_title ;;
    description: "Job Title"
  }

  dimension: reason_for_role {
    type: string
    sql: ${TABLE}.reason_for_role ;;
    description: "Justification for opening the role."
  }

  dimension: number_of_headcount_requested {
    type: number
    sql: ${TABLE}.number_of_headcount_requested ;;
    description: "Total headcount requested in the ticket."
  }

  dimension: worker_id {
    type: number
    sql: ${TABLE}.worker_id ;;
    description: "Worker ID of the Worker"
  }

  dimension: worker_name {
    type: string
    sql: ${TABLE}.worker_name ;;
    description: "The preferred name of the worker's manager."
  }

  dimension: worker_status {
    type: string
    sql: ${TABLE}.worker_status ;;
    description: "Employment hiring status of the worker. Possible statuses include: 

draft - Quote is still a draft
quote_requires_changes - Quote requires changes regarding worker details, contract details, etc.
pending_invite - Pending an invitation to be sent to the worker
invited - Invitation to join Deel has been sent to the worker
onboarding - Worker is currently onboarding (e.g. pending signatures or document submissions)
onboarding_at_risk - Worker onboarding is at risk, i.e. close to deadlines
onboarding_overdue - Worker onboarding steps (e.g. signatures, documents) are overdue
onboarded - Worker is fully-onboarded
active - Worker is active i.e. working
offboarding - Worker is offboarding
inactive - Worker is no longer active"
  }

  dimension_group: worker_start {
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
    sql: ${TABLE}.worker_start_date ;;
    description: "Start date of the worker. May differ from the Contract Start date if the worker has changed contracts in the past."
  }

  dimension: actual_job_title {
    type: string
    sql: ${TABLE}.actual_job_title ;;
    description: "Job Title"
  }

  dimension: worker_country {
    type: string
    sql: ${TABLE}.worker_country ;;
    description: "Contract Country"
  }

  dimension: resolved_department {
    type: string
    sql: ${TABLE}.resolved_department ;;
    description: "Department resolved by cascading logic."
  }

  dimension: resolved_dept_top_level {
    type: string
    sql: ${TABLE}.resolved_dept_top_level ;;
    description: "Top-level department resolved by cascading logic."
  }

  dimension: resolved_finance_dept {
    type: string
    sql: ${TABLE}.resolved_finance_dept ;;
    description: "Finance department resolved by cascading logic."
  }

  dimension: worker_manager {
    type: string
    sql: ${TABLE}.worker_manager ;;
    description: "The preferred name of the worker's manager."
  }

  dimension: worker_manager_route {
    type: string
    sql: ${TABLE}.worker_manager_route ;;
    description: "The hierarchy structure of the managers. It brings the name of every manager beginning from the direct manager all the way up to the CEO."
  }

  dimension: time_to_fill {
    type: number
    sql: ${TABLE}.time_to_fill ;;
    description: "The duration from the opening date to the filled date in days."
  }

  dimension: total_number_of_candidates {
    type: number
    sql: ${TABLE}.total_number_of_candidates ;;
    description: "The total number of candidates associated with the opening."
  }

  dimension: number_of_active_candidates {
    type: number
    sql: ${TABLE}.number_of_active_candidates ;;
    description: "The count of candidates currently in an active stage."
  }

  dimension: request_to_close_days {
    type: number
    sql: ${TABLE}.request_to_close_days ;;
    description: "Number of days between the Jira request creation and the opening being closed."
  }

  dimension: close_to_start_days {
    type: number
    sql: ${TABLE}.close_to_start_days ;;
    description: "Number of days between the opening being closed and the worker's start date."
  }

  dimension: total_time_to_start {
    type: number
    sql: ${TABLE}.total_time_to_start ;;
    description: "Total number of days from Jira request creation to worker start date."
  }

  dimension: target_vs_actual_start {
    type: number
    sql: ${TABLE}.target_vs_actual_start ;;
    description: "Difference in days between the target start date and the actual worker start date."
  }

  dimension: pipeline_status {
    type: string
    sql: ${TABLE}.pipeline_status ;;
    description: "Status of the opening in the hiring pipeline (e.g., Complete, Filled - No HRIS, Open - Approved, etc)."
  }

#}

}
