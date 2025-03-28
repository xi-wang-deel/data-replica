view: fact_deel_engage_deel_hq_goals {
  sql_table_name:
   -- if dev -- dev_analytics.engage.fact_deel_engage_deel_hq_goals
   -- if prod -- analytics.engage.fact_deel_engage_deel_hq_goals
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:03/27/25;;
## Updated date:03/27/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: goal_id {
    type: string
    sql: ${TABLE}.goal_id ;;
    description: "The goal ID"
  }

  dimension: path {
    type: string
    sql: ${TABLE}.path ;;
    description: "The goal path"
  }

  dimension: created_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.created_by_hris_organization_user_id ;;
    description: "hris user ID that created the goal"
  }

  dimension: goal_status_id {
    type: string
    sql: ${TABLE}.goal_status_id ;;
    description: "The goal status ID"
  }

  dimension: goal_1_title {
    label: "Parent Goal"
    type: string
    sql: ${TABLE}.goal_1_title ;;
    description: "The parent goal"
  }

  dimension: goal_2_title {
    label: "Sub Goal 2"
    type: string
    sql: ${TABLE}.goal_2_title ;;
    description: "The second sub goal under the parent goal - the sub goal of the first sub goal"
  }

  dimension: goal_3_title {
    label: "Sub Goal 3"
    type: string
    sql: ${TABLE}.goal_3_title ;;
    description: "The third sub goal under the parent goal - the sub goal of the second sub goal"
  }

  dimension: goal_4_title {
    label: "Sub Goal 4"
    type: string
    sql: ${TABLE}.goal_4_title ;;
    description: "The fourth sub goal under the parent goal - the sub goal of the third sub goal"
  }

  dimension: goal_5_title {
    label: "Sub Goal 5"
    type: string
    sql: ${TABLE}.goal_5_title ;;
    description: "The fifth sub goal under the parent goal - the sub goal of the fourth sub goal"
  }

  dimension: goal_6_title {
    label: "Sub Goal 6"
    type: string
    sql: ${TABLE}.goal_6_title ;;
    description: "The sixth sub goal under the parent goal - the sub goal of the fifth sub goal"
  }


##################
#---MEASURES---#
##################

  measure: count_goals {
    type: count
    description: "The goal ID"
  }

#}

}
