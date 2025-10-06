view: fact_compensation_org_metrics {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_hr.fact_compensation_org_metrics
   -- if prod -- analytics.deel_hr.fact_compensation_org_metrics
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'LEONARDO_RABAJOLI' ;;
## Created date:06/26/25;;
## Updated date:08/07/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: organization_id {
    primary_key: yes
    label: "Organization ID"
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The unique identifier for the organization associated with the compensation cycle."
  }

  dimension: organization_name {
    label: "Organization Name"
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "The name of the organization."
  }

  dimension: organization_default_currency {
    label: "Organization Default Currency"
    type: string
    sql: ${TABLE}.organization_default_currency ;;
    description: "The default currency code used by the organization."
  }

  dimension: organization_custom_currency_count {
    label: "Organization Custom Currency Count"
    type: number
    sql: ${TABLE}.organization_custom_currency_count ;;
    description: "The number of custom currencies defined for the organization."
  }

  dimension: is_using_custom_currencies {
    label: "Is Using Custom Currencies"
    type: yesno
    sql: ${TABLE}.is_using_custom_currencies ;;
    description: "Indicates whether the organization is using custom currencies."
  }

  dimension_group: org_created_at {
    group_label: "Org Created At"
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
    label: "Total Users"
    type: number
    sql: ${TABLE}.total_users ;;
    description: "The total number of users associated with the organization."
  }

  dimension: total_admin_users {
    label: "Total Admin Users"
    type: number
    sql: ${TABLE}.total_admin_users ;;
    description: "The total number of administrative users within the organization."
  }

  dimension: total_comp_cycles_created {
    label: "Total Comp Cycles Created"
    type: number
    sql: ${TABLE}.total_comp_cycles_created ;;
    description: "The total number of compensation cycles that have been created for the organization."
  }

  dimension: total_comp_cycles_closed {
    label: "Total Comp Cycles Closed"
    type: number
    sql: ${TABLE}.total_comp_cycles_closed ;;
    description: "The total number of compensation cycles that have been closed for the organization."
  }

  dimension: total_job_architectures {
    label: "Total Job Architectures"
    type: number
    sql: ${TABLE}.total_job_architectures ;;
    description: "The total number of job architectures defined by the organization."
  }

  dimension_group: first_job_architecture_created_at {
    group_label: "First Job Architecture Created At"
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
    label: "Total Job Architecture Creation Uploads"
    type: number
    sql: ${TABLE}.total_job_architecture_creation_uploads ;;
    description: "The total number of CSV uploads performed by the organization to create job architectures."
  }

  dimension: total_successful_job_architecture_creation_uploads {
    label: "Total Successful Job Architecture Creation Uploads"
    type: number
    sql: ${TABLE}.total_successful_job_architecture_creation_uploads ;;
    description: "The total number of successful CSV uploads performed by the organization to create job architectures."
  }

  dimension: total_job_architecture_updating_uploads {
    label: "Total Job Architecture Updating Uploads"
    type: number
    sql: ${TABLE}.total_job_architecture_updating_uploads ;;
    description: "The total number of CSV uploads performed by the organization to update existing job architectures."
  }

  dimension: total_successful_job_architecture_updating_uploads {
    label: "Total Successful Job Architecture Updating Uploads"
    type: number
    sql: ${TABLE}.total_successful_job_architecture_updating_uploads ;;
    description: "The total number of successful CSV uploads performed by the organization to update existing job architectures."
  }

  dimension_group: first_successful_csv_upload {
    group_label: "First Successful Csv Upload"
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

  dimension: subscription_status {
    type: string
    sql: ${TABLE}.subscription_status ;;
    description: "Current status of the subscription"
  }

  dimension: min_seats_committed {
    type: number
    sql: ${TABLE}.min_seats_committed ;;
    description: "Minimum seats committed"
  }

  dimension: min_period_committed {
    type: number
    sql: ${TABLE}.min_period_committed ;;
    description: "Minimum period committed in months"
  }

  dimension_group: subscription_start_date {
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
    sql: ${TABLE}.subscription_start_date ;;
    description: "Start date of the subscription"
  }

  dimension_group: subscription_expiration_date {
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
    sql: ${TABLE}.subscription_expiration_date ;;
    description: "Expiration date of the subscription"
  }

  dimension_group: subscription_cancelled_at {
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
    sql: ${TABLE}.subscription_cancelled_at ;;
    description: "Cancellation date of the subscription"
  }

#}

}
