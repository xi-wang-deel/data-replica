view: dim_deel_engage_review_cycle_task_feedbacks {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_review_cycle_task_feedbacks
   -- if prod -- analytics.engage.dim_deel_engage_review_cycle_task_feedbacks
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:03/24/25;;
## Updated date:03/24/25;;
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
    description: "The unique key"
  }

  dimension: review_cycle_task_id {
    type: string
    sql: ${TABLE}.review_cycle_task_id ;;
    description: "The review cycle task ID"
  }

  dimension: feedback_id {
    type: string
    sql: ${TABLE}.feedback_id ;;
    description: "The review cycle task review feedback ID"
  }

  dimension: feedback_type {
    type: string
    sql: ${TABLE}.feedback_type ;;
    description: ""
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "The review cycle task review created at timestamp"
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "The review cycle task review updated at timestamp"
  }

#}

##################
#---MEASURES---#
##################

  measure: count_review_cycle_task {
    type: count_distinct
    sql: ${TABLE}.review_cycle_task_id ;;
    description: "Count of ID of feedback cycle"
  }

  measure: count_feedbacks {
    type: count_distinct
    sql: ${TABLE}.feedback_id ;;
    description: "Count of ID of feedback cycle"
  }
}
