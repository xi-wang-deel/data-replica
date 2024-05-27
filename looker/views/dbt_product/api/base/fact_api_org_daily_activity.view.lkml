view: fact_api_org_daily_activity {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_api.fact_api_org_daily_activity
    -- if prod -- analytics.dbt_deel_api.fact_api_org_daily_activity
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:02/01/24;;
## Updated date:02/01/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [organization_id,
      resource,
      api_version,
      request_type
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension_group: activity_date {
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
    sql: ${TABLE}.activity_date ;;
    description: "The day of activity."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: resource {
    type: string
    sql: ${TABLE}.resource ;;
    description: "platform resource the request is using"
  }

  dimension: api_version {
    type: string
    sql: ${TABLE}.api_version ;;
    description: "the api version used e.g. v1, v2, etc"
  }

  dimension: request_type {
    type: string
    sql: ${TABLE}.request_type ;;
    description: "Type of API request. Can be one of:
direct: request made without an OAuth client id,
indirect: request made with an OAuth client id,
internal: request having the internal header or internal endpoint"
  }

  dimension: pk {
    type: string
    primary_key: yes
    hidden: yes
    sql: ${activity_date_raw}||${organization_id}||${resource} || ${api_version} ;;
  }

  dimension: count_post {
    type: number
    sql: ${TABLE}.count_post ;;
    description: "number of requests that are using POST request type"
  }

  dimension: count_patch {
    type: number
    sql: ${TABLE}.count_patch ;;
    description: "number of requests that are using PATCH request type"
  }

  dimension: count_delete {
    type: number
    sql: ${TABLE}.count_delete ;;
    description: "number of requests that are using DELETE request type"
  }

  dimension: count_put {
    type: number
    sql: ${TABLE}.count_put ;;
    description: "number of requests that are using PUT request type"
  }

  dimension: count_get {
    type: number
    sql: ${TABLE}.count_get ;;
    description: "number of requests that are using GET request type"
  }

  dimension: org_monthly_write_counts {
    type: number
    sql: ${TABLE}.org_monthly_write_counts ;;
    description: "monthly number of write requests per organization"
  }

  dimension: org_monthly_get_counts {
    type: number
    sql: ${TABLE}.org_monthly_get_counts ;;
    description: "monthly number of GET requests per organization"
  }

  dimension: is_org_monthly_active {
    type: yesno
    sql: ${TABLE}.is_org_monthly_active ;;
    description: "Flag whether the organization has actively used Deel API in a given month.
    Active usage implies that organization making at least 1 post, patch, put or delete request or 4 get request in a given month."
  }

  dimension: count_monthly_distinct_worker_id {
    type: number
    sql: ${TABLE}.count_monthly_distinct_worker_id ;;
    description: "count monthly distinct worker id; worker id is defined as the first string between the two // after /workers. E.g. /rest/v1/gp/workers/{worker_id}/payslips"
  }

  dimension: count_monthly_distinct_gp_worker_id {
    type: number
    sql: ${TABLE}.count_monthly_distinct_gp_worker_id ;;
    description: "count monthly distinct gp worker id; worker id is defined as the first string between the two // after /workers. E.g. /rest/v1/gp/workers/{worker_id}/payslips"
  }


  dimension: org_monthly_gp_write_counts {
    type: number
    sql: ${TABLE}.org_monthly_gp_write_counts ;;
    description: "monthly number of write requests per organization for gp api endpoints"
  }

  dimension: org_monthly_gp_get_counts {
    type: number
    sql: ${TABLE}.org_monthly_gp_get_counts ;;
    description: "monthly number of GET requests per organization for gp api endpoints"
  }

  dimension: is_org_monthly_using_gp_endpoint {
    type: yesno
    sql: ${TABLE}.is_org_monthly_using_gp_endpoint ;;
    description: "Flag whether the organization has actively used GP endpoint in a given month.
    Active usage implies that organization making at least 1 post, patch, put or delete gp request or 4 get gp request in a given month."
  }

  dimension: monthly_unique_resource_used_array {
    type: string
    sql: ${TABLE}.monthly_unique_resource_used_array ;;
    description: "array of number of resource used in text"
  }

  dimension: monthly_unique_resource_used_count {
    type: number
    sql: ${TABLE}.monthly_unique_resource_used_count ;;
    description: "monthly unique number of resource used"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_unique_organization {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "count of unique organizations"
    drill_fields: [detail*]
  }

  measure: count_unique_resource_synced {
    type: count_distinct
    sql: ${resource} ;;
    description: "count of unique resource synced"
    drill_fields: [detail*]
  }

  measure: count_unique_api_versions {
    type: count_distinct
    sql: ${api_version} ;;
    description: "count of unique api versions synced"
    drill_fields: [detail*]
  }

  measure: total_monthly_unique_workers_synced {
    type: sum_distinct
    sql_distinct_key: ${activity_date_month}||${organization_id} ;;
    sql: ${count_monthly_distinct_worker_id} ;;
    description: "Total number of unique workers synced"
    drill_fields: [detail*]
  }

  measure: total_unique_workers_synced_via_gp_endpoints {
    type: sum_distinct
    sql_distinct_key: ${activity_date_month}||${organization_id} ;;
    sql: ${count_monthly_distinct_gp_worker_id} ;;
    description: "Total number of unique gp workers synced"
    drill_fields: [detail*]
  }

  measure: total_post_requests {
    type: sum
    group_label: "API request measures"
    sql: ${count_post} ;;
    description: "total number of requests that are using POST request type"
    drill_fields: [detail*]
  }

  measure: total_patch_requests {
    type: sum
    group_label: "API request measures"
    sql: ${count_patch} ;;
    description: "total number of requests that are using PATCH request type"
    drill_fields: [detail*]
  }

  measure: total_delete_requests {
    type: sum
    group_label: "API request measures"
    sql: ${count_delete} ;;
    description: "total number of requests that are using DELETE request type"
    drill_fields: [detail*]
  }

  measure: total_put_requests {
    type: sum
    group_label: "API request measures"
    sql: ${count_put} ;;
    description: "total number of requests that are using PUT request type"
    drill_fields: [detail*]
  }

  measure: total_get_requests {
    type: sum
    group_label: "API request measures"
    sql: ${count_get} ;;
    description: "total number of requests that are using GET request type"
    drill_fields: [detail*]
  }

  measure: total_requests {
    type: sum
    group_label: "API request measures"
    sql: ${count_post} + ${count_patch} + ${count_delete} + ${count_put} + ${count_get} ;;
    description: "total number of requests"
    drill_fields: [detail*]
  }

#}

}
