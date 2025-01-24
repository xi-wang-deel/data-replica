view: dim_deel_engage_goal_reports {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_goal_reports
   -- if prod -- analytics.engage.dim_deel_engage_goal_reports
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:12/22/24;;
## Updated date:12/22/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: goal_report_id {
    primary_key: yes
    type: number
    sql: ${TABLE}.goal_report_id ;;
    description: "Unique identifier for each goal report"
  }

  dimension: company_id {
    type: number
    sql: ${TABLE}.company_id ;;
    description: "ID of the company associated with the goal report"
  }

  dimension_group: report_requested_at {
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
    sql: ${TABLE}.report_requested_at ;;
    description: "Timestamp when the goal report was requested"
  }

  dimension_group: report_generation_started_at {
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
    sql: ${TABLE}.report_generation_started_at ;;
    description: "Timestamp when the goal report generation process started"
  }

  dimension_group: report_generated_at {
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
    sql: ${TABLE}.report_generated_at ;;
    description: "Timestamp when the goal report was fully generated"
  }

  dimension_group: report_created_at {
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
    sql: ${TABLE}.report_created_at ;;
    description: "Timestamp when the goal report record was created"
  }

  dimension_group: report_updated_at {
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
    sql: ${TABLE}.report_updated_at ;;
    description: "Timestamp when the goal report record was last updated"
  }

#}

##################
#---MEASURES---#
##################

#{

  measure: count_goal_report_id {
    type: count_distinct
    sql: ${TABLE}.goal_report_id ;;
    description: "count of unique identifier for each goal report"
  }

}
