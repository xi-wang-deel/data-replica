view: fact_deel_engage_user_activity_daily {
  sql_table_name:
   -- if dev -- dev_analytics.engage.fact_deel_engage_user_activity_daily
   -- if prod -- analytics.engage.fact_deel_engage_user_activity_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PABLO_MARTINEZ' ;;
## Created date:08/19/25;;
## Updated date:08/19/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key for each row, generated from organization_id, reporting_date, user_id, and action"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID"
  }

  dimension_group: reporting_date {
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
    sql: ${TABLE}.reporting_date ;;
    description: "Reporting date"
  }

  dimension: hris_organization_user_id {
    type: string
    sql: ${TABLE}.hris_organization_user_id ;;
    description: "HRIS Organization User ID"
  }

  dimension: action {
    type: string
    sql: ${TABLE}.action ;;
    description: "The type of user action performed (e.g., goal_created, feedback_approved, survey_submitted)"
  }

  dimension: count_number_actions {
    type: number
    sql: ${TABLE}.count_number_actions ;;
    description: "The number of distinct objects or actions associated with this user, date, and action type"
  }

  dimension: module {
    type: string
    sql: ${TABLE}.module ;;
    description: "Module the action belongs to"
  }

##################
#---MEASURES---#
##################

  measure: count {
    hidden: yes
    type: count
  }


#}

}
