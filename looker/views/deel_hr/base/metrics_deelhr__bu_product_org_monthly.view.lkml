view: metrics_deelhr__bu_product_org_monthly {
  sql_table_name:
   -- if dev -- dev_analytics.core.metrics_deelhr__bu_product_org_monthly
   -- if prod -- analytics.core.metrics_deelhr__bu_product_org_monthly
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO_RABAJOLI' ;;
## Created date:08/28/25;;
## Updated date:08/28/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    label: "Unique Key"
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Serves as the primary key for the table, uniquely identifying each record."
  }

  dimension_group: reporting_month {
    type: time
    group_label: "1) Dates"
    sql: ${TABLE}.reporting_month ;;
    description: "The month for which the revenue and seat data is reported."
    timeframes: [
      month,
      quarter,
      year
    ]
  }

  dimension: organization_id {
    label: "Organization ID"
    group_label: "General Information"
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID"
  }

  dimension: business_unit {
    label: "Business Unit"
    group_label: "General Information"
    type: string
    sql: ${TABLE}.business_unit ;;
    description: "The business unit to which the organization belongs."
  }

  dimension: primary_product_code {
    label: "Primary Product Code"
    group_label: "General Information"
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "The primary product code of the product. Mapping done via seed (search_keywords_business_units_product_code_mapping)"
  }

  dimension: monthly_sum_features_used {
    label: "Monthly Sum Features Used"
    group_label: "General Information"
    type: number
    sql: ${TABLE}.monthly_sum_features_used ;;
    description: "Total count of features used by an organization in a given month"
  }

  dimension: is_first_time_using_workflows {
    label: "Is First Time Using Workflows"
    group_label: "Workflows Information"
    type: yesno
    sql: ${TABLE}.is_first_time_using_workflows ;;
    description: "Indicates if the organization is using workflows for the first time ever"
  }

  dimension: has_retained_workflow_from_previous_month {
    label: "Has Retained Workflow From Previous Month"
    group_label: "Workflows Information"
    type: yesno
    sql: ${TABLE}.has_retained_workflow_from_previous_month ;;
    description: "Indicates if the organization has retained the use of workflows from the previous month"
  }

  dimension: is_workflow_returning_after_gap {
    label: "Is Workflow Returning After Gap"
    group_label: "Workflows Information"
    type: yesno
    sql: ${TABLE}.is_workflow_returning_after_gap ;;
    description: "Indicates if the workflow is being used again after a gap (inactive the previous month but active in the current month)"
  }

  dimension: is_workflow_inactive_since_two_months_ago {
    label: "Is Workflow Inactive Since Two Months Ago"
    group_label: "Workflows Information"
    type: yesno
    sql: ${TABLE}.is_workflow_inactive_since_two_months_ago ;;
    description: "Indicates if the workflow has been inactive since two months ago"
  }

  dimension: is_first_time_using_custom_reports {
    label: "Is First Time Using Custom Reports"
    group_label: "Custom Reports Information"
    type: yesno
    sql: ${TABLE}.is_first_time_using_custom_reports ;;
    description: "Indicates if the organization is using custom reports for the first time ever"
  }

  dimension: has_retained_custom_report_from_previous_month {
    label: "Has Retained Custom Report From Previous Month"
    group_label: "Custom Reports Information"
    type: yesno
    sql: ${TABLE}.has_retained_custom_report_from_previous_month ;;
    description: "Indicates if the organization has retained the use of custom reports from the previous month"
  }

  dimension: is_custom_report_returning_after_gap {
    label: "Is Custom Report Returning After Gap"
    group_label: "Custom Reports Information"
    type: yesno
    sql: ${TABLE}.is_custom_report_returning_after_gap ;;
    description: "Indicates if the custom report is being used again after a gap (inactive the previous month but active in the current month)"
  }

  dimension: is_custom_report_inactive_since_two_months_ago {
    label: "Is Custom Report Inactive Since Two Months Ago"
    group_label: "Custom Reports Information"
    type: yesno
    sql: ${TABLE}.is_custom_report_inactive_since_two_months_ago ;;
    description: "Indicates if the custom report has been inactive since two months ago"
  }

  dimension: package_type {
    type: string
    group_label: "Plugins"
    sql: ${TABLE}.package_type ;;
    description: "The type of package associated with the plugin seat usage (e.g., subscription type or plan)."
  }

  dimension: plugin_total_seats {
    type: number
    group_label: "Plugins"
    sql: ${TABLE}.plugin_total_seats ;;
    description: "This is the greatest value of either 1. active legacy plugin seats 2. active platform plugin seats 3. contractual minimum seats"
  }

  dimension: engage_bundle_invoiced_user_count {
    type: string
    group_label: "Plugins"
    sql: ${TABLE}.engage_bundle_invoiced_user_count ;;
    description: "The number of users invoiced under the Engage HR Suite subscription fee."
  }

  dimension: has_engage_and_plugins {
    type: yesno
    group_label: "Plugins"
    sql: ${TABLE}.has_engage_and_plugins ;;
    description: "Indicates whether the organization has both Engage and plugin seats in use during the month."
  }

  dimension: has_more_active_plugin_than_engage_users {
    type: yesno
    group_label: "Plugins"
    sql: ${TABLE}.has_more_active_plugin_than_engage_users ;;
    description: "Indicates whether the number of active plugin seats exceeds the number of invoiced Engage users."
  }

  dimension: total_revenue_deel_plugins_mrr_in_usd {
    type: string
    group_label: "Plugins"
    sql: ${TABLE}.total_revenue_deel_plugins_mrr_in_usd ;;
    description: "The total monthly recurring revenue (MRR) in USD generated from Deel Plugins subscriptions."
  }

  dimension: total_revenue_deel_engage_mrr_in_usd {
    type: string
    group_label: "Plugins"
    sql: ${TABLE}.total_revenue_deel_engage_mrr_in_usd ;;
    description: "The total monthly recurring revenue (MRR) in USD generated from Deel Engage subscriptions."
  }


#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    #drill_fields: [detail*]
  }

#}

}
