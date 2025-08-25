view: fact_deel_engagement_responses {
  sql_table_name:
   -- if dev -- dev_people_analytics.marts.fact_deel_engagement_responses
   -- if prod -- people_analytics.marts.fact_deel_engagement_responses
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LUCAS_MANZATTO' ;;
## Created date:08/18/25;;
## Updated date:08/18/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Primary Key"
    primary_key: yes
    }

  dimension: worker_id {
    type: number
    sql: ${TABLE}.worker_id ;;
    description: "Worker ID of the Worker"
  }

  dimension: work_email {
    type: string
    sql: ${TABLE}.work_email ;;
    description: "The worker's work email address."
  }

  dimension: preferred_name {
    type: string
    sql: ${TABLE}.preferred_name ;;
    description: "The worker's full name."
  }

  dimension: survey_title {
    type: string
    sql: ${TABLE}.survey_title ;;
    description: "Title of the survey"
  }

  dimension: question_text {
    type: string
    sql: ${TABLE}.question_text ;;
    description: "The question text"
  }

  dimension: question_number {
    type: number
    sql: ${TABLE}.question_number ;;
    description: "Number of the engagement question."
  }

  dimension: selected_option_label {
    type: string
    sql: ${TABLE}.selected_option_label ;;
    description: "The answer options label"
  }

  dimension: selected_option_value {
    type: number
    sql: ${TABLE}.selected_option_value ;;
    description: "The answer options value"
  }

  dimension: rich_text_answer {
    type: string
    sql: ${TABLE}.rich_text_answer ;;
    description: "The text used in the answer"
  }

  dimension: answer_type {
    type: string
    sql: ${TABLE}.answer_type ;;
    description: "The classification of the answer type submitted by a respondent."
  }

  dimension_group: submitted_date {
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
    sql: ${TABLE}.submitted_date ;;
    description: "The timestamp when the survey submission was submitted"
  }

  dimension: rating_group {
    type: string
    sql: ${TABLE}.rating_group ;;
    description: "Rating group of the question (Unfavorable,Neutral,Favorable)."
  }

  dimension: factor {
    type: string
    sql: ${TABLE}.factor ;;
    description: "Category of the question based on the question number (Engagement,Leadership,Feedback & Recognition...)."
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

  dimension: contract_type_main {
    type: string
    sql: ${TABLE}.contract_type_main ;;
    description: "Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO
6. CMOD"
  }

  dimension: contract_country {
    type: string
    sql: ${TABLE}.contract_country ;;
    description: "The country code where the worker's contract is based."
  }

  dimension: region {
    type: string
    sql: ${TABLE}.region ;;
    description: "The region in the world where the worker is assigned"
  }

  dimension: department {
    type: string
    sql: ${TABLE}.department ;;
    description: "The worker department"
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "Legal entity name"
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: "Job Title"
  }

  dimension: tenure_months {
    type: number
    sql: ${TABLE}.tenure_months ;;
    description: "The number of months the worker has been with the company."
  }

  dimension: is_manager {
    type: yesno
    sql: ${TABLE}.is_manager ;;
    description: "A boolean indicating whether the worker is a manager."
  }

  dimension: manager_preferred_name {
    type: string
    sql: ${TABLE}.manager_preferred_name ;;
    description: "The preferred name of the worker's manager."
  }

  dimension: manager_work_email {
    type: string
    sql: ${TABLE}.manager_work_email ;;
    description: "The work email of the worker's manager."
  }

  dimension: is_survey_completed {
    type: yesno
    sql: ${TABLE}.is_survey_completed ;;
    description: "Flag to check if survey is completed."
  }

#}

##################
#----MEASURES----#
##################

#{

  # --- Counts per question ---
  measure: count_question_favorable {
    type: count
    filters: [rating_group: "Favorable"]
  }

  measure: count_question_unfavorable {
    type: count
    filters: [rating_group: "Unfavorable"]
  }

  measure: count_question_neutral {
    type: count
    filters: [rating_group: "Neutral"]
  }

  measure: total_responses {
    type: count
  }

  # --- Percentages per question ---
  measure: favorable_percentage {
    type: number
    sql: ${count_question_favorable} / NULLIF(${total_responses},0) ;;
    value_format: "0.00%"
  }

  measure: unfavorable_percentage {
    type: number
    sql: ${count_question_unfavorable} / NULLIF(${total_responses},0) ;;
    value_format: "0.00%"
  }

  measure: neutral_percentage {
    type: number
    sql: ${count_question_neutral} / NULLIF(${total_responses},0) ;;
    value_format: "0.00%"
  }

  measure: average_score {
    type: average
    sql: ${TABLE}.selected_option_value ;;
  }

  measure: percent_completed {
    type: number
    sql: 100.0 * SUM(CASE WHEN ${is_survey_completed} THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) ;;
    value_format_name: "percent_0"
    description: "Percentage of surveys completed"
  }

  measure: completed_surveys {
    type: count
    filters: [is_survey_completed: "yes"]
    description: "Count of completed surveys"
  }

  measure: total_surveys {
    type: count
    description: "Total number of surveys"
  }

#}

}
