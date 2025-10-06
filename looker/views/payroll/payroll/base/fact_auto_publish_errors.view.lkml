view: fact_auto_publish_errors {
  label: "payroll"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_auto_publish_errors
   -- if prod -- analytics.payroll.fact_auto_publish_errors
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:07/09/2025;;
## Updated date:09/07/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: auto_publish_run_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.auto_publish_run_id ;;
    description: "PK"
  }

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: "Payroll event id"
  }

  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}.legal_entity_id ;;
    description: "Legal entity id"
  }

  dimension: errors_list {
    type: string
    sql: ${TABLE}.errors_list ;;
    description: "Errors list"
  }

  dimension_group: expected_auto_published {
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
    sql: ${TABLE}.expected_auto_published_date ;;
    description: "Expected auto publish timestamp"
  }

  dimension: expected_auto_published_timezone {
    type: string
    sql: ${TABLE}.expected_auto_published_timezone ;;
    description: "Expected auto publishing timezone"
  }

  dimension_group: scheduled_auto_published {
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
    sql: ${TABLE}.scheduled_auto_published_at ;;
    description: "Time configured for auto publishing on the configured timezone"
  }

  dimension_group: actual_auto_published {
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
    sql: ${TABLE}.actual_auto_published_at ;;
    description: "Actual auto publish timestamp"
  }

#}

}
