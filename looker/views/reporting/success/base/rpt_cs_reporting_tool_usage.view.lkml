view: rpt_cs_reporting_tool_usage {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_success.rpt_cs_reporting_tool_usage
   -- if prod -- analytics.rpt_success.rpt_cs_reporting_tool_usage
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'GONCALO_REBELO' ;;
## Created date:03/19/25;;
## Updated date:03/19/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    group_label: "Identifiers"
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key of the model, consisting of Reporting Month & Organization ID."
  }

  dimension: organization_id {
    group_label: "Identifiers"
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The Deel organization ID extracted from the GS company"
  }

  dimension_group: reporting {
    timeframes: [
      month,
      quarter,
      year
    ]
    type: time
    sql: ${TABLE}.reporting_month ;;
    description: "Timeframe of the report."
  }

  dimension: is_active_in_month {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}.is_active_in_month ;;
    description: "A flag that determines whether or not the organization was active at the end of the reporting month."
  }

  dimension: is_high_value_client {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}.is_high_value_client ;;
    description: "Flag used to determine whether or not the client is considered 'high value' (when sorting clients by descending ARR and running a cumulative sum, the client is within the 'top' 80% of the revenue)."
  }

  dimension: csm_client_segment_current {
    group_label: "String Dimensions"
    type: string
    sql: ${TABLE}.csm_client_segment_current ;;
    description: "Organization CSM segment at the current date."
  }

  dimension: csm_name_current {
    group_label: "String Dimensions"
    type: string
    sql: ${TABLE}.csm_name_current ;;
    description: "Name of the CSM assigned to the organization at the current date."
  }

  dimension: csm_manager_name_current {
    group_label: "String Dimensions"
    type: string
    sql: ${TABLE}.csm_manager_name_current ;;
    description: "Name of the manager of the CSM assigned to the organization at the current date."
  }

  dimension: csm_client_segment {
    group_label: "String Dimensions"
    type: string
    sql: ${TABLE}.csm_client_segment ;;
    description: "Organization CSM segment at the reporting date."
  }

  dimension: csm_name {
    group_label: "String Dimensions"
    type: string
    sql: ${TABLE}.csm_name ;;
    description: "Name of the CSM assigned to the organization at the reporting date."
  }

  dimension: csm_manager_name {
    group_label: "String Dimensions"
    type: string
    sql: ${TABLE}.csm_manager_name ;;
    description: "Name of the manager of the CSM assigned to the organization at the reporting date."
  }

  dimension: reporting_usage_level {
    group_label: "String Dimensions"
    type: string
    sql: ${TABLE}.reporting_usage_level ;;
    description: "Indicates the level of usage of the Reporting Tool:
    * Low Usage: less than 10 times per month;
    * Medium Usage: 10 - 49 times per month;
    * High Usage: more than 49 times per month."
    hidden: yes
  }

  dimension: arr_usd {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.arr_usd ;;
    description: "SaaS revenue of the organization in the Reporting Month, multiplied by 12 (months)."
    value_format_name: usd_0
    hidden: yes
  }

  dimension: dashboard_usage {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.dashboard_usage ;;
    description: "Number of times a dashboard was used."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: custom_data_report_usage {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.custom_data_report_usage ;;
    description: "Number of times a custom data report was used."
    value_format_name: decimal_0
    hidden: yes
  }

  dimension: reporting_usage {
    group_label: "Metrics"
    type: number
    sql: ${TABLE}.reporting_usage ;;
    description: "Number of times the Reporting Tool was used (Dashboard Usage + Custom Data Report Usage)."
    value_format_name: decimal_0
    hidden: yes
  }
#}

}
