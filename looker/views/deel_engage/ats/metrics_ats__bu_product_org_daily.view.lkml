view: metrics_ats__bu_product_org_daily {
  sql_table_name:
   -- if dev -- dev_analytics.engage.metrics_ats__bu_product_org_daily
   -- if prod -- analytics.engage.metrics_ats__bu_product_org_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PABLO_MARTINEZ' ;;
## Created date:09/04/25;;
## Updated date:09/04/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "A surrogate key generated from the combination of reporting_date and organization_id to uniquely identify each row."
  }

  dimension: reporting_date {
    type: date
    sql: ${TABLE}.reporting_date ;;
    description: "The specific date for which the engagement metrics are reported."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Unique key"
  }

  dimension: is_ats_base_enabled {
    type: yesno
    sql: ${TABLE}.is_ats_base_enabled ;;
    description: "A boolean flag (true/false) indicating if the core ATS feature was enabled for the organization on the reporting date."
  }

  dimension: is_offer_email_customization_enabled {
    type: yesno
    sql: ${TABLE}.is_offer_email_customization_enabled ;;
    description: "A boolean flag (true/false) indicating if the offer email customization feature was enabled for the organization on the reporting date."
  }

  dimension: is_interview_scheduling_enabled {
    type: yesno
    sql: ${TABLE}.is_interview_scheduling_enabled ;;
    description: "A boolean flag (true/false) indicating if the interview scheduling feature was enabled for the organization on the reporting date."
  }

  dimension: is_email_integration_enabled {
    type: yesno
    sql: ${TABLE}.is_email_integration_enabled ;;
    description: "A boolean flag (true/false) indicating if the email integration feature was enabled for the organization on the reporting date."
  }

  dimension: is_any_ats_feature_enabled {
    type: yesno
    sql: ${TABLE}.is_any_ats_feature_enabled ;;
    description: "A boolean flag (true/false) indicating if at least one ATS feature was enabled for the organization on the reporting date."
  }

  dimension: count_jobs_created {
    type: number
    sql: ${TABLE}.count_jobs_created ;;
    description: "The total count of new jobs created by the organization on the reporting date."
  }

  dimension: count_candidates_created {
    type: number
    sql: ${TABLE}.count_candidates_created ;;
    description: "The total count of new candidates added by the organization on the reporting date."
  }

  dimension: count_candidate_emails_sent {
    type: number
    sql: ${TABLE}.count_candidate_emails_sent ;;
    description: "The total count of emails sent to candidates by the organization on the reporting date."
  }

  dimension: count_job_postings_created {
    type: number
    sql: ${TABLE}.count_job_postings_created ;;
    description: "The total count of new job postings created by the organization on the reporting date."
  }

  dimension: count_job_postings_publications {
    type: number
    sql: ${TABLE}.count_job_postings_publications ;;
    description: "The total count of job posting publications by the organization on the reporting date."
  }

  dimension: count_linkedin_job_boards_created {
    type: number
    sql: ${TABLE}.count_linkedin_job_boards_created ;;
    description: "The total count of LinkedIn job boards created by the organization on the reporting date."
  }

  dimension: count_external_career_pages_created {
    type: number
    sql: ${TABLE}.count_external_career_pages_created ;;
    description: "The total count of external career pages created by the organization on the reporting date."
  }

  dimension: count_application_evaluations {
    type: number
    sql: ${TABLE}.count_application_evaluations ;;
    description: "The total count of application evaluations performed by the organization on the reporting date."
  }

  dimension: count_interviews_scheduled {
    type: number
    sql: ${TABLE}.count_interviews_scheduled ;;
    description: "The total count of interviews scheduled by the organization on the reporting date."
  }

  dimension: count_interview_plans_created {
    type: number
    sql: ${TABLE}.count_interview_plans_created ;;
    description: "The total count of new interview plans created by the organization on the reporting date."
  }

  dimension: count_candidate_stage_changes {
    type: number
    sql: ${TABLE}.count_candidate_stage_changes ;;
    description: "The total count of candidate stage changes performed by the organization on the reporting date."
  }

#}

}
