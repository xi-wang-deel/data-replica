view: dim_deel_engage_ats_jobs {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_ats_jobs
   -- if prod -- analytics.engage.dim_deel_engage_ats_jobs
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

  dimension: job_employment_type_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.job_employment_type_id ;;
    description: "ATS Job Employment Types ID"
  }

  dimension: employment_type_id {
    type: string
    sql: ${TABLE}.employment_type_id ;;
    description: "ATS Job Employment Types employment Type ID"
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "ATS Employment Types Name"
  }

  dimension_group: job_employment_type_created_at {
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
    sql: ${TABLE}.job_employment_type_created_at ;;
    description: "The ATS job employment created at timestamp"
  }

  dimension_group: employment_type_created_at {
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
    sql: ${TABLE}.employment_type_created_at ;;
    description: "The ATS employment type created at timestamp"
  }

  dimension: job_id {
    type: string
    sql: ${TABLE}.job_id ;;
    description: "ATS Job Employment Types Job ID"
  }

  dimension: closure_reason_id {
    type: string
    sql: ${TABLE}.closure_reason_id ;;
    description: "ATS Jobs closure reason ID"
  }

  dimension: approval_rule_id {
    type: string
    sql: ${TABLE}.approval_rule_id ;;
    description: "ATS Jobs approval rule ID"
  }

  dimension: current_compensation_id {
    type: string
    sql: ${TABLE}.current_compensation_id ;;
    description: "ATS Jobs - current compensation ID"
  }

  dimension: created_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.created_by_hris_organization_user_id ;;
    description: "ATS Jobs - HRIS organization user ID that created the job"
  }

  dimension: updated_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.updated_by_hris_organization_user_id ;;
    description: "ATS Jobs - HRIS organization user ID that updated the job"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "ATS Jobs - organization ID"
  }

  dimension: approval_request_id {
    type: string
    sql: ${TABLE}.approval_request_id ;;
    description: "ATS Jobs - approval request ID"
  }

  dimension: title {
    type: string
    sql: ${TABLE}.title ;;
    description: "ATS Jobs  - job title"
  }

  dimension: status_enum {
    type: string
    sql: ${TABLE}.status_enum ;;
    description: "ATS Jobs status enum"
  }

  dimension: richtext_description {
    type: string
    sql: ${TABLE}.richtext_description ;;
    description: "ATS Jobs - job description"
  }

  dimension_group: job_created_at {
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
    sql: ${TABLE}.job_created_at ;;
    description: "ATS Jobs created at timestamp"
  }

  dimension_group: job_deleted_at {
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
    sql: ${TABLE}.job_deleted_at ;;
    description: "ATS Jobs deleted at timestamp"
  }

##################
#---MEASURES---#
##################

  measure: count_job_employment_type{
    type: count_distinct
    sql: ${TABLE}.job_employment_type_id ;;
    description: "Count of Job Employment Types"
  }

  measure: count_jobs{
    type: count_distinct
    sql: ${TABLE}.job_id ;;
    description: "Count of Jobs"
  }

  measure: count_closure_reasons{
    type: count_distinct
    sql: ${TABLE}.closure_reason_id ;;
    description: "Count of Closure Reasons"
  }

  measure: count_approval_rules {
    type: count_distinct
    sql: ${TABLE}.approval_rule_id ;;
    description: "Count of Approval Rules"
  }

  measure: count_organizations_with_jobs {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "Count of Organizations"
  }

#}

}
