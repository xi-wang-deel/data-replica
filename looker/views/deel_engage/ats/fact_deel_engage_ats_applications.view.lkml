view: fact_deel_engage_ats_applications {
  sql_table_name:
   -- if dev -- dev_analytics.engage.fact_deel_engage_ats_applications
   -- if prod -- analytics.engage.fact_deel_engage_ats_applications
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:03/06/25;;
## Updated date:03/06/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: application_activities_id {
    type: string
    sql: ${TABLE}.application_activities_id ;;
    description: "ATS Activities ID"
  }

  dimension: application_id {
    type: string
    sql: ${TABLE}.application_id ;;
    description: "ATS Application Application ID"
  }

  dimension: title {
    type: string
    sql: ${TABLE}.title ;;
    description: "ATS Application Title"
  }

  dimension: application_interview_plan_stage_id {
    type: string
    sql: ${TABLE}.application_interview_plan_stage_id ;;
    description: "ATS Application Interview Plan Stage ID"
  }

  dimension: activity_id {
    type: string
    sql: ${TABLE}.activity_id ;;
    description: "ATS Activity ID"
  }

  dimension: activity_source_id {
    type: string
    sql: ${TABLE}.activity_source_id ;;
    description: "ATS Application Activities Source ID"
  }

  dimension_group: application_activity_created_at {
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
    sql: ${TABLE}.application_activity_created_at ;;
    description: "ATS Application Created At timestamp"
  }

  dimension: candidate_id {
    type: string
    sql: ${TABLE}.candidate_id ;;
    description: "ATS Applications  candidate ID"
  }

  dimension: job_posting_id {
    type: string
    sql: ${TABLE}.job_posting_id ;;
    description: "ATS Applications  Job Posting ID"
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "ATS Applications  Created at Timestamp"
  }

  dimension_group: deleted_at {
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
    sql: ${TABLE}.deleted_at ;;
    description: "ATS Applications Deleted at Timestamp"
  }

  dimension: current_application_interview_plan_stage_id {
    type: string
    sql: ${TABLE}.current_application_interview_plan_stage_id ;;
    description: "ATS Applications current interview plan stage ID"
  }

  dimension: job_id {
    type: string
    sql: ${TABLE}.job_id ;;
    description: "ATS Applications  Job ID"
  }

  dimension: job_employment_type_id {
    type: string
    sql: ${TABLE}.job_employment_type_id ;;
    description: "ATS Applications Job employment type ID"
  }

  dimension: application_form_form_builder_form_submission_id {
    type: string
    sql: ${TABLE}.application_form_form_builder_form_submission_id ;;
    description: "ATS Applications builder form submission ID"
  }

  dimension_group: hired_at {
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
    sql: ${TABLE}.hired_at ;;
    description: "ATS Applications Hired at timestamp"
  }

  dimension: archivation_reason_id {
    type: string
    sql: ${TABLE}.archivation_reason_id ;;
    description: "ATS Applications Archive reason ID"
  }

  dimension_group: candidate_created_at {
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
    sql: ${TABLE}.candidate_created_at ;;
    description: "ATS Candidates Created at timestamp"
  }

  dimension_group: candidate_deleted_at {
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
    sql: ${TABLE}.candidate_deleted_at ;;
    description: "ATS Candidates deleted at timestamp"
  }

##################
#---MEASURES---#
##################

  measure: count_application_activities {
    type: count_distinct
    sql: ${TABLE}.application_activities_id ;;
    description: "Count of Application Activities"
  }

  measure: count_applications {
    type: count_distinct
    sql: ${TABLE}.application_id ;;
    description: "Count of Applications"
  }

  measure: count_jobs_with_applications {
    type: count_distinct
    sql: ${TABLE}.job_id ;;
    description: "Count of jobs"
  }

  measure: count_candidates {
    type: count_distinct
    sql: ${TABLE}.candidate_id ;;
    description: "Count of candidates"
  }


#}

}
