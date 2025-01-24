view: dim_deel_engage_journey_structure {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_journey_structure
   -- if prod -- analytics.engage.dim_deel_engage_journey_structure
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

  dimension: unique_key {
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Identifier for the company associated with the journey"
  }

  dimension: journey_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.journey_id ;;
    description: "Unique identifier for the journey"
  }

  dimension: company_id {
    type: number
    sql: ${TABLE}.company_id ;;
    description: "Identifier for the company associated with the journey"
  }

  dimension: journey_title {
    type: string
    sql: ${TABLE}.journey_title ;;
    description: "Title of the journey"
  }

  dimension: step_id {
    type: number
    sql: ${TABLE}.step_id ;;
    description: "Unique identifier for the journey step (referred to as section in the backend)"
  }

  dimension: step_title {
    type: string
    sql: ${TABLE}.step_title ;;
    description: "Title of the journey step (referred to as section in the backend)"
  }

  dimension: task_id {
    type: number
    sql: ${TABLE}.task_id ;;
    description: "Unique identifier for the journey task (referred to as section_item in the backend)"
  }

  dimension: visibility_id {
    type: number
    sql: ${TABLE}.visibility_id ;;
    description: "Visibility id for journeys"
  }

  dimension: task_type {
    type: string
    sql: ${TABLE}.task_type ;;
    description: "Type of task in the journey (referred to as section_item in the backend)"
  }

##################
#---DIMENSIONS---#
##################

  measure: count_journey_id {
    type: count_distinct
    sql: ${TABLE}.journey_id ;;
    description: "Count of journeys"
  }

  measure: count_task_id {
    type: count_distinct
    sql: ${TABLE}.task_id ;;
    description: "Count of tasks"
  }

  measure: count_step_id {
    type: count_distinct
    sql: ${TABLE}.step_id ;;
    description: "Count of steps"
  }

  measure: count_company_id {
    type: count_distinct
    sql: ${TABLE}.company_id ;;
    description: "Count of companies"
  }
#}

}
