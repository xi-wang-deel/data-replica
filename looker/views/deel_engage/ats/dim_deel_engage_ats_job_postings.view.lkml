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

  dimension: status_enum {
    type: string
    sql: ${TABLE}.status_enum ;;
    description: "ATS Job Postings - Status enum"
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

  dimension: is_visible_on_career_page {
    type: yesno
    sql: ${TABLE}.is_visible_on_career_page ;;
    description: "ATS Job Postings - Boolean flag, is visible on the career page"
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

  measure: count_job_postings_id {
    type: count_distinct
    sql: ${TABLE}.job_postings_id ;;
    description: "Count of distinct job postings"
  }

  measure: count_job_id {
    type: count_distinct
    sql: ${TABLE}.job_id ;;
    description: "Count of distinct jobs"
  }

#}

}
