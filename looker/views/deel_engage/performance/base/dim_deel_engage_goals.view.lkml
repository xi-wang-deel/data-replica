view: dim_deel_engage_goals {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_goals
   -- if prod -- analytics.engage.dim_deel_engage_goals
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

  dimension: goal_id {
    primary_key: yes
    type: number
    sql: ${TABLE}.goal_id ;;
    description: "Unique identifier for the goal"
  }

  dimension: legacy_parent_goal_id {
    type: number
    sql: ${TABLE}.legacy_parent_goal_id ;;
    description: "Identifier for the legacy parent goal, if applicable"
  }

  dimension: company_id {
    type: number
    sql: ${TABLE}.company_id ;;
    description: "Identifier for the company associated with the goal"
  }

  dimension: created_by_company_user_id {
    type: number
    sql: ${TABLE}.created_by_company_user_id ;;
    description: "Identifier for the company user who created the goal"
  }

  dimension: visibility_id {
    type: number
    sql: ${TABLE}.visibility_id ;;
    description: "Identifier representing the visibility settings for the goal"
  }

  dimension: goal_type_id {
    type: number
    sql: ${TABLE}.goal_type_id ;;
    description: "Identifier for the type of goal"
  }

  dimension: approved_by_company_user_id {
    type: number
    sql: ${TABLE}.approved_by_company_user_id ;;
    description: "Identifier for the company user who approved the goal"
  }

  dimension: rejected_by_company_user_id {
    type: number
    sql: ${TABLE}.rejected_by_company_user_id ;;
    description: "Identifier for the company user who rejected the goal"
  }

  dimension: marked_as_pending_by_company_user_id {
    type: number
    sql: ${TABLE}.marked_as_pending_by_company_user_id ;;
    description: "Identifier for the company user who marked the goal as pending"
  }

  dimension: goal_title {
    type: string
    sql: ${TABLE}.goal_title ;;
    description: "Title or name of the goal"
  }

  dimension: goal_path {
    type: string
    sql: ${TABLE}.goal_path ;;
    description: "Path representing the goal hierarchy"
  }

  dimension: should_sub_goals_inherit_visibility {
    type: yesno
    sql: ${TABLE}.should_sub_goals_inherit_visibility ;;
    description: "Indicates if sub-goals should inherit the parent goal's visibility"
  }

  dimension: linked_goals {
    type: string
    sql: ${TABLE}.linked_goals ;;
    description: ""
  }

  dimension: count_linked_goals {
    type: number
    sql: ${TABLE}.count_linked_goals ;;
    description: ""
  }

  dimension_group: starts_at {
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
    sql: ${TABLE}.starts_at ;;
    description: "Timestamp when the goal starts"
  }

  dimension_group: due_at {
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
    sql: ${TABLE}.due_at ;;
    description: "Timestamp when the goal is due"
  }

  dimension_group: deleted_at {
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
    sql: ${TABLE}.deleted_at ;;
    description: "Timestamp when the goal was deleted"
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
    description: "Timestamp when the goal was created"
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
    description: "Timestamp when the goal was last updated"
  }

  dimension_group: approved_at {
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
    sql: ${TABLE}.approved_at ;;
    description: "Timestamp when the goal was approved"
  }

  dimension_group: rejected_at {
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
    sql: ${TABLE}.rejected_at ;;
    description: "Timestamp when the goal was rejected"
  }

  dimension_group: marked_as_pending_at {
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
    sql: ${TABLE}.marked_as_pending_at ;;
    description: "Timestamp when the goal was marked as pending"
  }

#}

##################
#---MEASURES---#
##################

  measure: count_goal_id {
    type: count_distinct
    sql: ${TABLE}.goal_id ;;
    description: "Count of unique identifier for the goal"
  }

}
