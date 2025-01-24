view: dim_deel_engage_feedback_cycle_task_hierarchy {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_feedback_cycle_task_hierarchy
   -- if prod -- analytics.engage.dim_deel_engage_feedback_cycle_task_hierarchy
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

  dimension: unique_key {
    hidden: yes
    primary_key: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "The unique key"
  }

  dimension: feedback_cycle_id {
    type: string
    sql: ${TABLE}.feedback_cycle_id ;;
    description: "Primary identifier for the feedback cycle"
  }

  dimension: company_id {
    type: number
    sql: ${TABLE}.company_id ;;
    description: "Identifier for the company associated with the feedback cycle"
  }

  dimension: feedback_cycle_title {
    type: string
    sql: ${TABLE}.feedback_cycle_title ;;
    description: "Title of the feedback cycle"
  }

  dimension_group: feedback_cycle_created_at {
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
    sql: ${TABLE}.feedback_cycle_created_at ;;
    description: "Timestamp when the feedback cycle was created"
  }

  dimension_group: feedback_cycle_updated_at {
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
    sql: ${TABLE}.feedback_cycle_updated_at ;;
    description: "Timestamp when the feedback cycle was last updated"
  }

  dimension: feedback_cycle_task_id {
    type: number
    sql: ${TABLE}.feedback_cycle_task_id ;;
    description: "Primary identifier for the feedback cycle task"
  }

  dimension: company_user_id {
    type: number
    sql: ${TABLE}.company_user_id ;;
    description: "Identifier for the company user associated with the feedback cycle task"
  }

  dimension: feedback_cycle_task_type {
    type: string
    sql: ${TABLE}.feedback_cycle_task_type ;;
    description: "Type of feedback cycle task (e.g. writing, review)"
  }

  dimension_group: feedback_cycle_task_created_at {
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
    sql: ${TABLE}.feedback_cycle_task_created_at ;;
    description: "Timestamp when the feedback cycle task was created"
  }

  dimension_group: feedback_cycle_task_updated_at {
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
    sql: ${TABLE}.feedback_cycle_task_updated_at ;;
    description: "Timestamp when the feedback cycle task was last updated"
  }

  dimension: is_completed {
    type: yesno
    sql: ${TABLE}.is_completed ;;
    description: "Indicates whether the feedback cycle is completed"
  }

  dimension_group: completed_at {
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
    sql: ${TABLE}.completed_at ;;
    description: "Timestamp when the feedback cycle was marked as completed"
  }

  dimension: is_feedback_cycle_completed {
    type: yesno
    sql: ${TABLE}.is_feedback_cycle_completed ;;
    description: "Flag showing if all tasks within the feedback cycle have been completed"
  }

  dimension_group: feedback_cycle_completed_at {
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
    sql: ${TABLE}.feedback_cycle_completed_at ;;
    description: "Timestamp when the last task in the feedback cycle was completed"
  }

#}

##################
#---MEASURES---#
##################

  measure: count_feedback_cycle_id {
    type: count_distinct
    sql: ${TABLE}.feedback_cycle_id ;;
    description: "count of primary identifier for the feedback cycle"
  }

}
