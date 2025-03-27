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
## Created date:03/24/25;;
## Updated date:03/24/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key"
  }

  dimension: journey_id {
    type: string
    sql: ${TABLE}.journey_id ;;
    description: "The journey ID"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The organization ID with the journey"
  }

  dimension: visibility_type {
    type: string
    sql: ${TABLE}.visibility_type ;;
    description: "TBD"
  }

  dimension: journey_title {
    type: string
    sql: ${TABLE}.journey_title ;;
    description: "The journey title"
  }

  dimension: journey_type {
    type: string
    sql: ${TABLE}.journey_type ;;
    description: "TBD"
  }

  dimension_group: journey_created_at {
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
    sql: ${TABLE}.journey_created_at ;;
    description: "Journeys created at timestamp"
  }

  dimension_group: journey_published_at {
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
    sql: ${TABLE}.journey_published_at ;;
    description: "Journeys published at timestamp"
  }

  dimension: created_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.created_by_hris_organization_user_id ;;
    description: "The HRIS user ID that created the journey"
  }

  dimension: description {
    type: string
    sql: ${TABLE}.description ;;
    description: "The journey description"
  }

  dimension: step_id {
    type: string
    sql: ${TABLE}.step_id ;;
    description: "Journey steps ID"
  }

  dimension: step_title {
    type: string
    sql: ${TABLE}.step_title ;;
    description: "JOurney step Title"
  }

  dimension: task_id {
    type: string
    sql: ${TABLE}.step_title ;;
    description: "Journey step task"
  }

  dimension: task_type {
    type: string
    sql: ${TABLE}.task_type ;;
    description: "TBD"
  }

  dimension_group: task_created_at {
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
    sql: ${TABLE}.task_created_at ;;
    description: "Journey step items created at timestamp"
  }

#}

##################
#---MEASURES---#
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
