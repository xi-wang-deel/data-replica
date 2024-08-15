view: rpt_gainsight_disengaged_clients {
  sql_table_name:
  -- if dev -- dev_analytics.dbt_success.rpt_gainsight_disengaged_clients
  -- if prod -- analytics.dbt_success.rpt_gainsight_disengaged_clients
  ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JULIANO_GARCIA' ;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: reporting_month {
    type: date_month
    sql: ${TABLE}.reporting_month ;;
    description: "The month on which the metric is reported"
  }

  dimension: reporting_day {
    type: date
    sql: ${TABLE}.reporting_day ;;
    description: "The day which the metric is reported for that month. Always the last day of the month"
  }

  dimension: sf_account_id {
    type: string
    hidden: yes
    sql: ${TABLE}.sf_account_id ;;
    description: "Salesforce Account ID"
  }

  dimension: last_activity_date {
    type: date
    sql: ${TABLE}.last_activity_date ;;
    description: "The data taht the last engaged activity happened"
  }

  dimension: days_since_last_activity {
    type: number
    value_format_name: decimal_0
    sql: ${TABLE}.days_since_last_activity ;;
    description: "Number of days between the reporting date and the last engaged activity prior to that date"
  }

  dimension: is_disengaged {
    type: yesno
    sql: ${TABLE}.is_disengaged ;;
    description: "Defines if that customer is considered as disengaged in the reporting month"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: included_clients {
    label: "# Active Clients"
    description: "Number of Active clients in Gainsight. Conditions: Active in Gainsight, CSM Owned and Last month SaaS Revenue > 0"
    sql:${sf_account_id} ;;
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: disengaged_clients_num {
    label: "# Disengaged Clients"
    description: "Number of Disengaged Clients"
    sql:${sf_account_id} ;;
    filters: [is_disengaged : "yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: disengaged_clients_perc {
    label: "% Disengaged Clients"
    description: "% of Disengaged Clients"
    sql:${disengaged_clients_num} / nullif(${included_clients}, 0) ;;
    type: number
    value_format_name: percent_2
  }

#}

}
