include: "../base/rpt_cs_reporting_tool_usage.view.lkml"

view: +rpt_cs_reporting_tool_usage {

##################
#---PARAMETERS---#
##################

#{

#}

##################
#------SETS------#
##################

#{

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: reporting_usage_level_vlooker {
    group_label: "String Dimensions"
    label: "Reporting Usage Level"
    description: "Indicates the level of usage of the Reporting Tool:
    * Low Usage: less than 10 times per month;
    * Medium Usage: 10 - 49 times per month;
    * High Usage: more than 49 times per month."
    sql:
      case
        when ${reporting_usage_level} = 'low usage' then '1. low usage'
        when ${reporting_usage_level} = 'medium usage' then '2. medium usage'
        when ${reporting_usage_level} = 'high usage' then '3. high usage'
      end
    ;;
    type: string
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_organizations {
    label: "Count Organizations"
    description: "Count of organizations."
    sql: ${organization_id};;
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: count_active_organizations {
    label: "Count Active Organizations"
    description: "Count of active organizations."
    sql: ${organization_id};;
    filters: [is_active_in_month: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: count_high_value_organizations {
    label: "Count High Value Organizations"
    description: "Count of 'High Value' organizations (when sorting organizations by descending ARR and running a cumulative sum, the organization is within the 'top' 80% of the revenue)."
    sql: ${organization_id};;
    filters: [is_high_value_client: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: count_active_high_value_organizations {
    label: "Count Active High Value Organizations"
    description: "Count of active 'High Value' organizations (when sorting organizations by descending ARR and running a cumulative sum, the organization is within the 'top' 80% of the revenue)."
    sql: ${organization_id};;
    filters: [is_active_in_month: "Yes", is_high_value_client: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: total_arr_usd {
    label: "Total ARR USD"
    description: "Total SaaS revenue of the organizations in the Reporting Month, multiplied by 12 (months)."
    sql: ${arr_usd};;
    type: sum
    value_format_name: usd_0
  }

  measure: average_arr_usd {
    label: "AVG ARR USD"
    description: "Average SaaS revenue of the organizations in the Reporting Month, multiplied by 12 (months)."
    sql: ${arr_usd};;
    type: average
    value_format_name: usd_0
  }

  measure: total_dashboard_usage {
    label: "Total Dashboard Usage"
    description: "Total number of times a dashboard was used."
    sql: ${dashboard_usage};;
    type: sum
    value_format_name: decimal_0
  }

  measure: average_dashboard_usage {
    label: "AVG Dashboard Usage"
    description: "Average number of times a dashboard was used."
    sql: ${dashboard_usage};;
    type: average
    value_format_name: decimal_0
  }

  measure: total_custom_data_report_usage {
    label: "Total Custom Data Report Usage"
    description: "Total number of times a custom data report was used."
    sql: ${custom_data_report_usage};;
    type: sum
    value_format_name: decimal_0
  }

  measure: average_custom_data_report_usage {
    label: "AVG Custom Data Report Usage"
    description: "Average number of times a custom data report was used."
    sql: ${custom_data_report_usage};;
    type: average
    value_format_name: decimal_0
  }

  measure: total_reporting_usage {
    label: "Total Reporting Tool Usage"
    description: "Total number of times the Reporting Tool was used (Total Dashboard Usage + Total Custom Data Report Usage)."
    sql: ${reporting_usage};;
    type: sum
    value_format_name: decimal_0
  }

  measure: avg_reporting_usage {
    label: "AVG Reporting Tool Usage"
    description: "Average number of times the Reporting Tool was used per organizations (Total Dashboard Usage + Total Custom Data Report Usage)."
    sql: ${reporting_usage};;
    type: average
    value_format_name: decimal_0
  }

#}

}
