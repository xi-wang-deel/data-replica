view: dim_deel_engage_goal_statuses {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_goal_statuses
   -- if prod -- analytics.engage.dim_deel_engage_goal_statuses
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
    description: "unique key"
  }

  dimension: goal_id {
    type: number
    sql: ${TABLE}.goal_id ;;
    description: "ID of the goal associated with the status"
  }

  dimension: goal_status {
    type: string
    sql: ${TABLE}.goal_status ;;
    description: "Slugified version of the goal status label"
  }

  dimension_group: status_created_at {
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
    sql: ${TABLE}.status_created_at ;;
    description: "Timestamp when the goal status was created"
  }

#}

##################
#---DIMENSIONS---#
##################

  measure: count_goal_id {
    type: count_distinct
    sql: ${TABLE}.goal_id ;;
    description: "Count ID of the goal associated with the status"
  }


}
