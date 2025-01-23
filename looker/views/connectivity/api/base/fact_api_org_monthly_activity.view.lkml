view: fact_api_org_monthly_activity {
  sql_table_name:
    -- if dev -- dev_analytics.connectivity.fact_api_org_monthly_activity
    -- if prod -- analytics.connectivity.fact_api_org_monthly_activity
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:01/16/24;;
## Updated date:14/10/24;;
## Description:'This table returns active months of organizations using API with one row per organization_id and month. Active implies that organization is actively using Deel API or has a webhook subscription in a given month';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension_group: activity_month {
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    datatype: date
    sql: ${TABLE}.activity_month ;;
    description: "The month of activity."
  }

  dimension: primary_key {
    hidden: yes
    primary_key: yes
    type: string
    sql: ${TABLE}.organization_id||${TABLE}.activity_month ;;
  }

  dimension: request_type {
    type: string
    sql: ${TABLE}.request_type ;;
    description: "Type of API usage activity, can be from Deel API requests or webhook subscriptions.
    direct: request made without an OAuth client id
    indirect: request made with an OAuth client id or webhook subscription URL contains zapier.com
    internal: request made to internal or engage endpoint or webhook subscription URL contains deel.com"
  }

  dimension: has_active_api_usage {
    type: yesno
    sql: ${TABLE}.has_active_api_usage  ;;
    description: "Flag whether the organization has active usage of Deel API"
  }

  dimension: is_org_actively_using_api {
    type: yesno
    sql: ${TABLE}.is_org_actively_using_api ;;
    description: "Flag whether the organization has actively used Deel API in a given month.
    Active usage implies that organization making at least 1 post, patch, put or delete request or 4 get request in a given month."
  }

  dimension: is_org_subscribed_to_webhook {
    type: yesno
    sql: ${TABLE}.is_org_subscribed_to_webhook ;;
    description: "Flag whether the organization has subscribed to a webhook in a given month.
    Active subscription implies that the webhook status must be enabled and not deleted."
  }

  dimension: is_api_adopted {
    type: yesno
    sql: ${has_active_api_usage} AND ${request_type} in ('direct','indirect') ;;
    description: "Organization that has is_org_actively_using_api OR is_org_subscribed_to_webhook"
  }

  dimension: is_org_monthly_using_gp_endpoint {
    type: yesno
    sql: ${TABLE}.is_org_monthly_using_gp_endpoint ;;
    description: "Flag whether the organization has actively used GP endpoint in a given month.
    Active usage implies that organization making at least 1 post, patch, put or delete gp request or 4 get gp request in a given month."
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_organization {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "count unique organizations"
  }

  measure: count_active_using_api_organization {
    type: count_distinct
    filters: [is_org_actively_using_api: "yes"]
    sql: ${organization_id} ;;
    description: "count of organizations that are actively using API; Active usage implies that organization making at least 1 post, patch, put or delete request or 4 get request in a given month."
  }

  measure: count_webhook_subscribed_organization {
    type: count_distinct
    filters: [is_org_subscribed_to_webhook: "yes"]
    sql: ${organization_id} ;;
    description: "count of organizations that subscribed to webhook"
  }

  measure: count_api_adopted_organization {
    type: count_distinct
    filters: [is_api_adopted: "yes"]
    sql: ${organization_id} ;;
    description: "count of organizations that are either actively using API or subscribed to webhook"
  }

  measure: count_gp_endpoint_using_organization {
    type: count_distinct
    filters: [is_org_monthly_using_gp_endpoint: "yes"]
    sql: ${organization_id} ;;
    description: "count of organizations that are using gp endpoints"
  }
  measure: count_api_requests {
    type: sum
    sql: ${TABLE}.count_api_requests ;;
    description: "Total number of API requests made by the organization in a given month, including direct and indirect use."
  }

  measure: count_webhook_subs {
    type: sum
    sql: ${TABLE}.count_webhook_subs ;;
    description: "Total number of webhook subscriptions by the organization in a given month, including direct and indirect use."
  }
#}

}
