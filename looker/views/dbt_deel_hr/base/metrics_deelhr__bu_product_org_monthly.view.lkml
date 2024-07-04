view: metrics_deelhr__bu_product_org_monthly {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_core.metrics_deelhr__bu_product_org_monthly
   -- if prod -- analytics.dbt_core.metrics_deelhr__bu_product_org_monthly
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:06/25/24;;
## Updated date:06/25/24;;
## Description:'';;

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

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Serves as the primary key for the table, uniquely identifying each record."
  }

  dimension_group: reporting_month {
    type: time
    group_label: "1) Dates"
    sql: ${TABLE}.reporting_month ;;
    timeframes: [
      date,
      month
    ]
  }

  dimension: organization_id {
    type: string
    group_label: "General Information"
    sql: ${TABLE}.organization_id ;;
    description: ""
  }

  dimension: business_unit {
    type: string
    group_label: "General Information"
    sql: ${TABLE}.business_unit ;;
    description: ""
  }

  dimension: primary_product_code {
    type: string
    group_label: "General Information"
    sql: ${TABLE}.primary_product_code ;;
    description: ""
  }

  dimension: monthly_sum_features_used {
    type: number
    group_label: "General Information"
    sql: ${TABLE}.monthly_sum_features_used ;;
    description: "sum of all features used in a given month"
  }

  dimension: is_first_time_using_workflows {
    type: yesno
    group_label: "Workflows Information"
    sql: ${TABLE}.is_first_time_using_workflows ;;
    description: ""
  }

  dimension: has_retained_workflow_from_previous_month {
    type: yesno
    group_label: "Workflows Information"
    sql: ${TABLE}.has_retained_workflow_from_previous_month ;;
    description: ""
  }

  dimension: is_workflow_returning_after_gap {
    type: yesno
    group_label: "Workflows Information"
    sql: ${TABLE}.is_workflow_returning_after_gap ;;
    description: ""
  }

  dimension: is_workflow_inactive_since_two_months_ago {
    type: yesno
    group_label: "Workflows Information"
    sql: ${TABLE}.is_workflow_inactive_since_two_months_ago ;;
    description: ""
  }

  dimension: is_first_time_using_custom_reports {
    type: yesno
    group_label: "Custom Reports Information"
    sql: ${TABLE}.is_first_time_using_custom_reports ;;
    description: ""
  }

  dimension: has_retained_custom_report_from_previous_month {
    type: yesno
    group_label: "Custom Reports Information"
    sql: ${TABLE}.has_retained_custom_report_from_previous_month ;;
    description: ""
  }

  dimension: is_custom_report_returning_after_gap {
    type: yesno
    group_label: "Custom Reports Information"
    sql: ${TABLE}.is_custom_report_returning_after_gap ;;
    description: ""
  }

  dimension: is_custom_report_inactive_since_two_months_ago {
    type: yesno
    group_label: "Custom Reports Information"
    sql: ${TABLE}.is_custom_report_inactive_since_two_months_ago ;;
    description: ""
  }





#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
