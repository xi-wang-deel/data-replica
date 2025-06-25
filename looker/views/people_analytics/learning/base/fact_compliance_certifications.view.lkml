view: fact_compliance_certifications {
  sql_table_name:
   -- if dev -- dev_people_analytics.marts.fact_compliance_certifications
   -- if prod -- people_analytics.marts.fact_compliance_certifications
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LUCAS_MANZATTO' ;;
## Created date:06/24/25;;
## Updated date:06/24/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: user_id {
    type: string
    sql: ${TABLE}.user_id ;;
    description: "ID of the HRIS organization user to whom the task is assigned"
  }

  dimension: worker_id {
    type: number
    sql: ${TABLE}.worker_id ;;
    description: "Worker ID of the hris profile"
  }

  dimension: work_email {
    type: string
    sql: ${TABLE}.work_email ;;
    description: "User work email"
  }

  dimension: preferred_name {
    type: string
    sql: ${TABLE}.preferred_name ;;
    description: "Employee preferred name"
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

  dimension: course_name {
    type: string
    sql: ${TABLE}.course_name ;;
    description: "Cleaned course name mapped from raw course titles. Used to standardize naming across multiple sources such as Deel Engage and Big DOT for reporting purposes."
  }

  dimension: course_category {
    type: string
    sql: ${TABLE}.course_category ;;
    description: "Cleaned course category mapped from raw course titles. Used to standardize naming across multiple sources such as Deel Engage and Big DOT for reporting purposes."
  }

  dimension: source {
    type: string
    sql: ${TABLE}.source ;;
    description: "Identifies the origin of the training assignment. Possible values include 'Big DOT', 'Deel Journeys', 'Deel Learning - Single Courses', 'Atlantic Money', 'EAG'."
  }

  dimension: enrollment_date {
    type: date
    sql: ${TABLE}.enrollment_date ;;
    description: "The date when the user was enrolled in the course."
  }

  dimension: completion_date {
    type: date
    sql: ${TABLE}.completion_date ;;
    description: "The date on which the course was marked as completed by the user."
  }

  dimension: renewal_date {
    type: date
    sql: ${TABLE}.renewal_date ;;
    description: "The date by which the course must be retaken. Calculated as 365 days after completion_date."
  }

  dimension: course_status {
    type: string
    sql: ${TABLE}.course_status ;;
    description: "Represents the course completion status for a user:
  Completed: 100% progress
  In Progress: More than 0% but less than 100%
  Not Started: 0% progress
  Overdue: Exceeded the one year renewal limit"
  }

#}

}
