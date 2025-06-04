view: dim_deel_engage_goal_cycles_milestones {
  sql_table_name: 
   -- if dev -- dev_analytics.engage.dim_deel_engage_goal_cycles_milestones
   -- if prod -- analytics.engage.dim_deel_engage_goal_cycles_milestones
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'PABLO_MARTINEZ' ;;
## Created date:06/04/25;;
## Updated date:06/04/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key of the table composed of goal_id, goal_cycle_id and milestone_id."
  }

  dimension: goal_id {
    type: string
    sql: ${TABLE}.goal_id ;;
    description: "Goal associated with the goal cycle"
  }

  dimension: goal_cycle_id {
    type: string
    sql: ${TABLE}.goal_cycle_id ;;
    description: "Goal Cycles primary key"
  }

  dimension: goal_cycle_title {
    type: string
    sql: ${TABLE}.goal_cycle_title ;;
    description: "Title of the goal cycle"
  }

  dimension: milestone_id {
    type: string
    sql: ${TABLE}.milestone_id ;;
    description: "Primary key (UUID)"
  }

  dimension: milestone_name {
    type: string
    sql: ${TABLE}.milestone_name ;;
    description: "Name of the milestone"
  }

  dimension_group: milestone_start_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.milestone_start_date ;;
    description: "Date when the milestone starts"
  }

  dimension_group: milestone_end_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.milestone_end_date ;;
    description: "Date when the milestone ends"
  }

#}

}