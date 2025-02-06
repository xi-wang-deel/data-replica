view: fact_ashby_candidates {
  sql_table_name:
   -- if dev -- dev_people_analytics.dbt_recruiting.fact_ashby_candidates
   -- if prod -- people_analytics.dbt_recruiting.fact_ashby_candidates
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARLON_MORO' ;;
## Created date:02/06/25;;
## Updated date:02/06/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: candidate_id {
    type: string
    sql: ${TABLE}.candidate_id ;;
    description: "The unique identifier for the candidate data"
  }

  dimension: worker_id {
    type: number
    sql: ${TABLE}.worker_id ;;
    description: "Worker ID of the hris profile"
  }

  dimension: hris_profile_id {
    type: number
    sql: ${TABLE}.hris_profile_id ;;
    description: "The profile id of a worker on Deel HRIS."
  }

  dimension: candidate_name {
    type: string
    sql: ${TABLE}.candidate_name ;;
    description: "The name of the candidate"
  }

  dimension: candidate_email_address {
    type: string
    sql: ${TABLE}.candidate_email_address ;;
    description: "The email address of the candidate"
  }

  dimension: candidate_last_company {
    type: string
    sql: ${TABLE}.candidate_last_company ;;
    description: "The name of the last company the candidate worked for"
  }

  dimension: candidate_last_position {
    type: string
    sql: ${TABLE}.candidate_last_position ;;
    description: "The name of the last position the candidate held"
  }

  dimension: candidate_city_name {
    type: string
    sql: ${TABLE}.candidate_city_name ;;
    description: "The city that the candidate provided"
  }

  dimension: candidate_region_name {
    type: string
    sql: ${TABLE}.candidate_region_name ;;
    description: "The region that the candidate provided"
  }

  dimension: candidate_country_name {
    type: string
    sql: ${TABLE}.candidate_country_name ;;
    description: "The country that the candidate provided"
  }

  dimension: origin {
    type: string
    sql: ${TABLE}.origin ;;
    description: "The origin of the candidate (e.g., job board, referral)"
  }

  dimension: source_title {
    type: string
    sql: ${TABLE}.source_title ;;
    description: "The title of the source through which the candidate’s Job Considerations were created."
  }

  dimension: source_type_title {
    type: string
    sql: ${TABLE}.source_type_title ;;
    description: "The title of the source type through which the candidate’s Job Considerations were created."
  }

  dimension: last_applied_job_title {
    type: string
    sql: ${TABLE}.last_applied_job_title ;;
    description: "The last (timewise) job title a candidate applied for"
  }

  dimension: last_applied_job_team_name {
    type: string
    sql: ${TABLE}.last_applied_job_team_name ;;
    description: "The last (timewise) job team name a candidate applied for"
  }

  dimension: last_applied_hc_planning_group {
    type: string
    sql: ${TABLE}.last_applied_hc_planning_group ;;
    description: "The HC planning group for the last applied job team"
  }

  dimension: last_hired_job_title {
    type: string
    sql: ${TABLE}.last_hired_job_title ;;
    description: "The job title of the last hired application of the candidate"
  }

  dimension: last_hired_job_team_name {
    type: string
    sql: ${TABLE}.last_hired_job_team_name ;;
    description: "The team name of the last hired application of the candidate"
  }

  dimension: last_hired_hc_planning_group {
    type: string
    sql: ${TABLE}.last_hired_hc_planning_group ;;
    description: "The HC planning group for the last hired job team"
  }

  dimension: preferred_name {
    type: string
    sql: ${TABLE}.preferred_name ;;
    description: "Employee preferred name"
  }

  dimension: manager_preferred_name {
    type: string
    sql: ${TABLE}.manager_preferred_name ;;
    description: "The preferred name of the worker manager"
  }

  dimension: residence_country {
    type: string
    sql: ${TABLE}.residence_country ;;
    description: "Employment country"
  }

  dimension: deeler_status {
    type: string
    sql: ${TABLE}.deeler_status ;;
    description: "The simplified status of a worker. It comprises only the following statuses: Active, terminated and onboarding"
  }

  dimension: tenure_days {
    type: number
    sql: ${TABLE}.tenure_days ;;
    description: "How many completed days the worker is in Deel. If the worker was terminated, it indicates how many days the worker was in Deel from the start date until the termination date"
  }

  measure: total_applications_count {
    type: sum
    sql: ${TABLE}.total_applications_count ;;
    description: "The total number of applications the candidate has"
  }
  
  measure: total_applied_jobs_count {
    type: sum
    sql: ${TABLE}.total_applied_jobs_count ;;
    description: "The total number of jobs the candidate has applied for"
  }
  
  measure: total_teams_applied_count {
    type: sum
    sql: ${TABLE}.total_teams_applied_count ;;
    description: "The sum of all different teams a candidate applied for in Deel"
  }
  
  dimension: total_source_channels_count {
    type: number
    sql: ${TABLE}.total_source_channels_count ;;
    description: "The sum of all different sources a candidate used to apply for a job in Deel"
  }
  
  dimension: overall_application_span_days {
    type: number
    sql: ${TABLE}.overall_application_span_days ;;
    description: "The span of days between the first and last applications a candidate made"
  }
  
  measure: max_stage_reached {
    type: max
    sql: ${TABLE}.max_stage_reached ;;
    description: "The max (numeric) stage that a candidate reached in any of their applications."
  }
  
  measure: total_transfer_application {
    type: sum
    sql: ${TABLE}.total_transfer_application ;;
    description: "The sum of times when the candidate had a transfer application"
  }
  
  measure: min_avg_recommendation {
    type: min
    sql: ${TABLE}.min_avg_recommendation ;;
    description: "The minimum average recommendation a candidate had across all their applications. The recommendation goes from 1 to 4, being 1: Strong No, 2: No, 3: Yes, 4: Strong yes"
  }
  
  measure: max_avg_recommendation {
    type: max
    sql: ${TABLE}.max_avg_recommendation ;;
    description: "The maximum average recommendation a candidate had across all their applications. The recommendation goes from 1 to 4, being 1: Strong No, 2: No, 3: Yes, 4: Strong yes"
  }
  
  dimension: last_avg_recommendation {
    type: number
    sql: ${TABLE}.last_avg_recommendation ;;
    description: "The last (timewise) average recommendation a candidate had across all their applications.
    The recommendation goes from 1 to 4, being 1: Strong No, 2: No, 3: Yes, 4: Strong yes"
  }
  
  dimension: last_days_to_hire {
    type: number
    sql: ${TABLE}.last_days_to_hire ;;
    description: "The last (timewise) days duration until the candidate was hired, from the application opening until its closing."
  }
  
  measure: times_deel_rejected {
    type: sum
    sql: ${TABLE}.times_deel_rejected ;;
    description: "How many times the candidate was rejected by Deel, across all their applications. This number can be bigger than 1 per application, as some candidates can be reassigned to new jobs interviews within the same application"
  }
  
  measure: times_candidate_withdrew {
    type: sum
    sql: ${TABLE}.times_candidate_withdrew ;;
    description: "How many times the candidate withdrew from the application, across all their applications."
  }
  
  measure: times_archived_other_reason {
    type: sum
    sql: ${TABLE}.times_archived_other_reason ;;
    description: "How many times the candidate's application was archived, by reasons other than Rejected by Deel of candidate's withdraw from the application, across all their applications."
  }
  
  measure: times_offer_made {
    type: sum
    sql: ${TABLE}.times_offer_made ;;
    description: "How many times an offer was made to the candidate, across all their applications."
  }
  
  measure: times_hired {
    type: sum
    sql: ${TABLE}.times_hired ;;
    description: "How many times candidate was hired, across all their applications. This number can be bigger than 1, as it is possible to the candidate to apply for internal jobs"
  }
  
  dimension: has_candidate_applied {
    type: yesno
    sql: ${TABLE}.has_candidate_applied ;;
    description: "Boolean showing if the candidate has applied for any job"
  }

  dimension: is_deeler {
    type: yesno
    sql: ${TABLE}.is_deeler ;;
    description: "Boolean showing if the candidate is a Deeler. In this case, we are considering the candidates that were hired at any point of time"
  }

  dimension: is_deel_record_found {
    type: yesno
    sql: ${TABLE}.is_deel_record_found ;;
    description: "Boolean indicating if the internal Deel record for the candidate was found. When the candidate is not a Deeler, then this flag will be null"
  }

  dimension: is_worker_active {
    type: yesno
    sql: ${TABLE}.is_worker_active ;;
    description: "Boolean indicating if the worker is active. Checks if they have already started and didn't terminate yet."
  }

  dimension: has_open_applications {
    type: yesno
    sql: ${TABLE}.has_open_applications ;;
    description: "Indicates whether the candidate may have open job applications"
  }

  dimension: is_last_applied_job_matching_hired {
    type: yesno
    sql: ${TABLE}.is_last_applied_job_matching_hired ;;
    description: "Boolean indicating if the last applied job and the last hired job are the same"
  }

  dimension_group: first_overall_applied_date {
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
    sql: ${TABLE}.first_overall_applied_date ;;
    description: "The first time ever a candidate has applied for a job in Deel"
  }

  dimension_group: last_overall_applied_date {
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
    sql: ${TABLE}.last_overall_applied_date ;;
    description: "The last time ever a candidate has applied for a job in Deel"
  }

  dimension_group: candidate_data_created_at {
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
    sql: ${TABLE}.candidate_data_created_at ;;
    description: "When the candidate data was created"
  }

  dimension_group: candidate_data_updated_at {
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
    sql: ${TABLE}.candidate_data_updated_at ;;
    description: "When the candidate data was last updated"
  }

  dimension_group: added_at {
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
    sql: ${TABLE}.added_at ;;
    description: "The date when the candidate record was added to the system"
  }

measure: count_candidates {
  type: count_distinct
  description: "The number of distinct candidates"
  sql: ${candidate_id}  ;;
}

  
  measure: count_candidates_open_applications {
    label: "Count Candidates with Open Applications"
    description: "The number of distinct candidates with open applications"
    type: count_distinct
    sql: case when ${has_open_applications} then ${candidate_id} end  ;;
  }
#}

}
