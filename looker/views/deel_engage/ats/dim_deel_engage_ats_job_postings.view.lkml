view: dim_deel_engage_ats_job_postings {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_ats_job_postings
   -- if prod -- analytics.engage.dim_deel_engage_ats_job_postings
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

  dimension: job_postings_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.job_postings_id ;;
    description: "ATS Job Postings - ID"
  }

  dimension: job_board_id {
    type: string
    sql: ${TABLE}.job_board_id ;;
    description: "ATS Job Board - ID"
  }

  dimension: job_board_type {
    type: string
    sql: ${TABLE}.job_board_type ;;
    description: "Type of the Job Board"
  }

  dimension: job_board_status {
    type: string
    sql: ${TABLE}.job_board_status ;;
    description: "Status of the Job Board"
  }

  dimension: career_page_title {
    type: string
    sql: ${TABLE}.career_page_title ;;
    description: "Title of the Career Page"
  }

  dimension: is_career_page_primary {
    type: yesno
    sql: ${TABLE}.is_career_page_primary ;;
    description: "Flag indicating if the External career page the primary one"
  }

  dimension: created_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.created_by_hris_organization_user_id ;;
    description: "ATS Job Postings - the HRIS organization user id that created the job posting"
  }

  dimension: updated_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.updated_by_hris_organization_user_id ;;
    description: "ATS Job Postings - the HRIS organization user id that updated the job posting"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "ATS Job Postings - Organization ID"
  }

  dimension: application_form_id {
    type: string
    sql: ${TABLE}.application_form_id ;;
    description: "ATS Job Postings - Application Form ID"
  }

  dimension: job_id {
    type: string
    sql: ${TABLE}.job_id ;;
    description: "ATS Job Postings - Job ID"
  }

  dimension: job_posting_current_state {
    type: string
    sql: ${TABLE}.job_posting_current_state ;;
    description: "ATS Job Postings - Job Posting Current State"
  }

  dimension_group: published_at {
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
    sql: ${TABLE}.published_at ;;
    description: "ATS Job Postings published at timestamp"
  }

  dimension: title {
    type: string
    sql: ${TABLE}.title ;;
    description: "ATS Job Postings - Title"
  }

  dimension: richtext_description {
    type: string
    sql: ${TABLE}.richtext_description ;;
    description: "ATS Job Postings - Description"
  }

  dimension: is_compensation_visible {
    type: yesno
    sql: ${TABLE}.is_compensation_visible ;;
    description: "ATS Job Postings - Boolean flag, is compensation visible"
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
    description: "ATS Job Postings deleted at timestamp"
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
    description: "ATS Job Postings created at timestamp"
  }

##################
#---MEASURES---#
##################

  measure: count_job_postings {
    type: count_distinct
    sql: ${TABLE}.job_postings_id ;;
    description: "Count of distinct job postings"
  }

  measure: count_job_id {
    type: count_distinct
    sql: ${TABLE}.job_id ;;
    description: "Count of distinct jobs"
  }

  measure: count_job_board_id {
    type: count_distinct
    sql: ${TABLE}.job_board_id ;;
    description: "Count of ATS Job Boards"
  }

#}

}
