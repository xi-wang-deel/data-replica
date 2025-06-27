view: fact_compensation_org_metrics {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_hr.fact_compensation_org_metrics
   -- if prod -- analytics.deel_hr.fact_compensation_org_metrics
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'FLORIS_EEKEN' ;;
## Created date:06/26/25;;
## Updated date:06/26/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    primary_key: yes
    description: "The unique identifier for the organization associated with the compensation cycle."
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "The name of the organization."
  }

  dimension: organization_default_currency {
    type: string
    sql: ${TABLE}.organization_default_currency ;;
    description: "The default currency code used by the organization."
  }

  dimension: organization_custom_currency_count {
    type: number
    sql: ${TABLE}.organization_custom_currency_count ;;
    description: "The number of custom currencies defined for the organization."
  }

  dimension: is_using_custom_currencies {
    type: yesno
    sql: ${TABLE}.is_using_custom_currencies ;;
    description: "Indicates whether the organization is using custom currencies."
  }

  dimension_group: org_created_at {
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
    sql: ${TABLE}.org_created_at ;;
    description: "The timestamp when the organization was created."
  }

  dimension: total_users {
    type: number
    sql: ${TABLE}.total_users ;;
    description: "The total number of users associated with the organization."
  }

  dimension: total_admin_users {
    type: number
    sql: ${TABLE}.total_admin_users ;;
    description: "The total number of administrative users within the organization."
  }

  dimension: total_comp_cycles_created {
    type: number
    sql: ${TABLE}.total_comp_cycles_created ;;
    description: "The total number of compensation cycles that have been created for the organization."
  }

  dimension: total_comp_cycles_closed {
    type: number
    sql: ${TABLE}.total_comp_cycles_closed ;;
    description: "The total number of compensation cycles that have been closed for the organization."
  }

  dimension: total_job_architectures {
    type: number
    sql: ${TABLE}.total_job_architectures ;;
    description: "The total number of job architectures defined by the organization."
  }

  dimension_group: first_job_architecture_created_at {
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
    sql: ${TABLE}.first_job_architecture_created_at ;;
    description: "The timestamp when the first job architecture was created by the organization."
  }

  dimension: total_job_architecture_creation_uploads {
    type: number
    sql: ${TABLE}.total_job_architecture_creation_uploads ;;
    description: "The total number of CSV uploads performed by the organization to create job architectures."
  }

  dimension: total_successful_job_architecture_creation_uploads {
    type: number
    sql: ${TABLE}.total_successful_job_architecture_creation_uploads ;;
    description: "The total number of successful CSV uploads performed by the organization to create job architectures."
  }

  dimension: total_job_architecture_updating_uploads {
    type: number
    sql: ${TABLE}.total_job_architecture_updating_uploads ;;
    description: "The total number of CSV uploads performed by the organization to update existing job architectures."
  }

  dimension: total_successful_job_architecture_updating_uploads {
    type: number
    sql: ${TABLE}.total_successful_job_architecture_updating_uploads ;;
    description: "The total number of successful CSV uploads performed by the organization to update existing job architectures."
  }

  dimension_group: first_successful_csv_upload {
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
    sql: ${TABLE}.first_successful_csv_upload ;;
    description: "The first time where the organisation recorded a successful csv upload."
  }

#}

}
