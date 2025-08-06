view: fact_time_off_managers_monthly_amplitude_events {
  sql_table_name:
   -- if dev -- dev_analytics.deel_hr.fact_time_off_managers_monthly_amplitude_events
   -- if prod -- analytics.deel_hr.fact_time_off_managers_monthly_amplitude_events
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO_RABAJOLI' ;;
## Created date:08/05/25;;
## Updated date:08/05/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "PK of the table"
  }

  dimension_group: reporting {
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}.reporting_month ;;
  }

  dimension: hris_profile_id {
    type: number
    sql: ${TABLE}.hris_profile_id ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
  }

  dimension: count_time_off_dashboard_views {
    type: number
    sql: ${TABLE}.count_time_off_dashboard_views ;;
    description: "Count of the monthly time off team dashboard views"
  }

  dimension: count_sessions_with_time_off_dashboard_views {
    type: number
    sql: ${TABLE}.count_sessions_with_time_off_dashboard_views ;;
    description: "Count of the monthly sessions with at least 1 time off team dashboard view"
  }

  dimension: count_calendar_views {
    type: number
    sql: ${TABLE}.count_calendar_views ;;
    description: "Count of the monthly calendar views"
  }

  dimension: count_sessions_with_calendar_views {
    type: number
    sql: ${TABLE}.count_sessions_with_calendar_views ;;
    description: "Count of the monthly sessions with at least 1 calendar view"
  }

#}
  measure: count {
    type: count
    drill_fields: []
  }
}
