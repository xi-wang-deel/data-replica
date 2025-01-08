view: dim_deel_engage_feedback_cycle_task_feedbacks {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_feedback_cycle_task_feedbacks
   -- if prod -- analytics.engage.dim_deel_engage_feedback_cycle_task_feedbacks
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:12/23/24;;
## Updated date:12/23/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique identifier"
  }

  dimension: feedback_cycle_task_id {
    type: number
    sql: ${TABLE}.feedback_cycle_task_id ;;
    description: "ID of feedback cycle"
  }

  dimension: feedback_id {
    type: number
    sql: ${TABLE}.feedback_id ;;
    description: "Primary identifier for the feedback record"
  }

  dimension: feedback_type {
    type: string
    sql: ${TABLE}.feedback_type ;;
    description: "Type of feedback being provided (e.g. peer, self-review)"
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
    description: "Timestamp when the feedback was created"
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
    description: "Timestamp when the feedback was last updated"
  }
#}

##################
#---MEASURES---#
##################

  measure: count_feedback_cycle_task_id {
    type: count_distinct
    sql: ${TABLE}.feedback_cycle_task_id ;;
    description: "Count of ID of feedback cycle"
  }
}
