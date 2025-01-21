view: rpt_payroll_settings_aggregation_daily {
  label: "rpt_payroll_settings_aggregation_daily"
  sql_table_name:
   -- if dev -- sand_joaod_analytics.rpt_payroll.rpt_payroll_settings_aggregation_daily
   -- if prod -- analytics.rpt_payroll.rpt_payroll_settings_aggregation_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 2025-01-17;;
## Updated date: 2025-01-17;;
## Description: 'Model with payroll settings aggregated numbers, allowing to track daily or monthly the evolution of payroll settings';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: calendar_date {
    type: date
    primary_key: yes
    sql: ${TABLE}.calendar_date ;;
    description: "Calendar date. It is the model's date spine"
  }

#}

##################
#----MEASURE----#
##################

#{

  measure: active_payroll_settings {
    type: sum
    group_label: "Daily Metrics"
    sql: ${TABLE}.active_payroll_settings ;;
    description: "Number of active payroll settings, at daily basis"
  }

  measure: deactivated_payroll_settings {
    type: sum
    group_label: "Daily Metrics"
    sql: ${TABLE}.deactivated_payroll_settings ;;
    description: "Number of deactivated payroll settings, at daily basis"
  }

  measure: new_payroll_settings {
    type: sum
    group_label: "Daily Metrics"
    sql: ${TABLE}.new_payroll_settings ;;
    description: "Number of new payroll settings created, at daily basis"
  }

  measure: temporary_payroll_settings {
    type: sum
    group_label: "Daily Metrics"
    sql: ${TABLE}.temporary_payroll_settings ;;
    description: "Number of payroll settings created and deactivated in the same period, at daily basis"
  }

  measure: retention {
    type: sum
    group_label: "Daily Metrics"
    value_format: "0.00%"
    sql: ${TABLE}.retention ;;
    description: "Retention in percentage at daily basis. Calculated as:
    the number of active IDs in the start of the period (last number) - the IDs deactivated + the IDs created and deactivated in the same period"
  }

  measure: active_payroll_settings_monthly {
    type: sum
    group_label: "Monthly Metrics"
    sql: ${TABLE}.active_payroll_settings_monthly ;;
    description: "Number of active payroll settings, at monthly basis."
  }

  measure: temporary_payroll_settings_monthly {
    type: sum
    group_label: "Monthly Metrics"
    sql: ${TABLE}.temporary_payroll_settings_monthly ;;
    description: "Number of active payroll settings created and deactivated in the same period, at monthly basis"
  }

  measure: deactivated_payroll_settings_monthly {
    type: sum
    group_label: "Monthly Metrics"
    sql: ${TABLE}.deactivated_payroll_settings_monthly ;;
    description: "Number of deactivated payroll settings, at monthly basis"
  }

  measure: new_payroll_settings_monthly {
    type: sum
    group_label: "Monthly Metrics"
    sql: ${TABLE}.new_payroll_settings_monthly ;;
    description: "Number of new payroll settings created, at monthly basis"
  }

  measure: retention_monthly {
    type: sum
    group_label: "Monthly Metrics"
    value_format: "0.00%"
    sql: ${TABLE}.retention_monthly ;;
    description: "Retention in percentage at monthly basis. Calculated as:
    the number of active IDs in the start of the period (last number) - the IDs deactivated + the IDs created and deactivated in the same period"
  }

#}

}
