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
## Created date:09/03/24;;
## Updated date:09/03/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: id {
    type: string
    hidden: yes
    sql: ${TABLE}.id ;;
    description: "Unique key representing a SF Account per month."
  }

  dimension: reporting_date {
    type: date
    hidden: yes
    sql: ${TABLE}.reporting_date ;;
    description: "The day which the metric is reported"
  }

  dimension: organization_id {
    type: number
    hidden: yes
    sql: ${TABLE}.organization_id ;;
    description: "Deel Organization ID"
  }

  dimension: account_id {
    type: string
    hidden: yes
    sql: ${TABLE}.account_id ;;
    description: "Salesforce Account ID"
  }

  dimension: csm_segment {
    type: string
    hidden: yes
    sql: ${TABLE}.csm_segment ;;
    description: "CSM Segment defined in Salesforce"
  }

  dimension: last_month_saas_revenue {
    type: number
    hidden: yes
    sql: ${TABLE}.last_month_saas_revenue ;;
    description: "Client's last month SaaS revenue"
  }

  dimension: last_activity_date {
    type: date
    sql: ${TABLE}.last_activity_date ;;
    description: "Date of the last relevant activatity in Gainsight"
  }

  dimension: days_since_last_activity {
    type: number
    sql: ${TABLE}.days_since_last_activity ;;
    description: "Number of days since the last relevant activity"
  }

  dimension: is_last_day_of_month_or_today {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_last_day_of_month_or_today ;;
    description: "Flags if it's the last day of the month or today"
  }

  dimension: is_last_day_of_week_or_today {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_last_day_of_week_or_today ;;
    description: "Flags if it's the last day of the week or today"
  }

  dimension: is_disengaged_30_days {
    type: yesno
    sql: ${TABLE}.is_disengaged_30_days ;;
    description: "Flag is the client is clasisfied as disengaged with the 30 days definition"
  }

  dimension: is_disengaged {
    type: yesno
    sql: ${TABLE}.is_disengaged ;;
    description: "Flag if the client is classified as disengaged with the new segment-based definiton"
  }

#}

}
