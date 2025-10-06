view: dim_deel_engage_ats_interview_plans {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_ats_interview_plans
   -- if prod -- analytics.engage.dim_deel_engage_ats_interview_plans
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

  dimension: job_interview_plan_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.job_interview_plan_id ;;
    description: "ATS Job Interview Plans unique ID"
  }

  dimension: interview_plan_id {
    type: string
    sql: ${TABLE}.interview_plan_id ;;
    description: "ATS Job Interview Plans - interview plan ID"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "ATS Job Interview Plans organization ID"
  }

  dimension: workflow_id {
    type: number
    sql: ${TABLE}.workflow_id ;;
    description: "ATS Job Interview Plans ID workflow ID"
  }

  dimension: job_id {
    type: string
    sql: ${TABLE}.job_id ;;
    description: "ATS Job Interview Plans Job ID"
  }

  dimension_group: job_interview_plan_deleted_at {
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
    sql: ${TABLE}.job_interview_plan_deleted_at ;;
    description: "ATS Job Interview Plans deleted at timestamp"
  }

  dimension_group: job_interview_plan_created_at {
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
    sql: ${TABLE}.job_interview_plan_created_at ;;
    description: "ATS Job Interview Plans created at timestamp"
  }

  dimension: title {
    type: string
    sql: ${TABLE}.title ;;
    description: "The ATS interview plan title"
  }

  dimension: richtext_description {
    type: string
    sql: ${TABLE}.richtext_description ;;
    description: "The ATS interview plan description"
  }

  dimension_group: interview_plan_created_at {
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
    sql: ${TABLE}.interview_plan_created_at ;;
    description: "The ATS interview plan created at timestamp"
  }

  dimension_group: interview_plan_deleted_at {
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
    sql: ${TABLE}.interview_plan_deleted_at ;;
    description: "The ATS interview plan deleted at timestamp"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "The ATS interview plan status"
  }

##################
#---MEASURES---#
##################

  measure: count_job_interview_plans {
    type: count_distinct
    sql: ${TABLE}.job_interview_plan_id ;;
    description: "Count of Job Interview Plans"
  }

  measure: count_interview_plans {
    type: count_distinct
    sql: ${TABLE}.interview_plan_id ;;
    description: "Count of Interview Plans"
  }

#}

}
