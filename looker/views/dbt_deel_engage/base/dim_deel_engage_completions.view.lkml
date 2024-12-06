view: dim_deel_engage_completions {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_completions
   -- if prod -- analytics.engage.dim_deel_engage_completions
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:12/04/24;;
## Updated date:12/04/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: completion_id {
    primary_key: yes
    type: number
    sql: ${TABLE}.completion_id ;;
    description: "Unique ID representing the completion record for a journey task"
  }

  dimension: completable_id {
    type: number
    sql: ${TABLE}.completable_id ;;
    description: "ID of the item or task that can be completed within the journey"
  }

  dimension: user_id {
    type: number
    sql: ${TABLE}.user_id ;;
    description: "ID of the user who completed the task or journey item"
  }

  dimension: journey_repetition_id {
    type: number
    sql: ${TABLE}.journey_repetition_id ;;
    description: "ID of the journey repetition associated with this completion"
  }

  dimension: assignment_id {
    type: number
    sql: ${TABLE}.assignment_id ;;
    description: "ID of the specific assignment linked to this completion"
  }

  dimension: force_completed_by_company_user_id {
    type: number
    sql: ${TABLE}.force_completed_by_company_user_id ;;
    description: "ID of the user who marked the completion as forced"
  }

  dimension: completable_type {
    type: string
    sql: ${TABLE}.completable_type ;;
    description: "Type of completable item, indicating the task or journey item"
  }

  dimension: percentage {
    type: number
    value_format: "0\%"
    sql: ${TABLE}.percentage ;;
    description: "Completion percentage of the journey task or item"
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
    description: "Timestamp when the completion record was created"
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
    description: "Timestamp when the completion record was last updated"
  }

##################
#---MEASURES---#
##################

  measure: count_completions {
    type: count_distinct
    sql: ${TABLE}.completion_id ;;
    description: "Count of completions"
  }

  measure: count_of_completion_assignments{
    type: count_distinct
    sql: ${TABLE}.assignment_id ;;
    description: "count of completion assignments "
  }

  measure: count_of_journey_repetitions {
    type: count_distinct
    sql: ${TABLE}.journey_repetition_id ;;
    description: "count of journey repetitions"
  }
#}

}
