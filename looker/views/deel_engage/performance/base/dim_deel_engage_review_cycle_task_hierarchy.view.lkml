view: dim_deel_engage_review_cycle_task_hierarchy {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_review_cycle_task_hierarchy
   -- if prod -- analytics.engage.dim_deel_engage_review_cycle_task_hierarchy
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:03/24/25;;
## Updated date:03/24/25;;
## Description:'';;

# ############
# #---SETS---#
# ############

#{
  set: detail {
    fields: [
      review_cycle_id,
      organization_id,
      review_cycle_title
      ]
  }


#}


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

  dimension: review_cycle_id {
    type: string
    sql: ${TABLE}.review_cycle_id ;;
    description: "Review Cycle, primary Key"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "ID of the organization with the review cycle"
  }

  dimension: review_cycle_title {
    type: string
    sql: ${TABLE}.review_cycle_title ;;
    description: "Title of the review cycle"
  }

  dimension_group: review_cycle_created_at {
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
    sql: ${TABLE}.review_cycle_created_at ;;
    description: "Review cycles created at timestamp  "
  }

  dimension_group: review_cycle_updated_at {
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
    sql: ${TABLE}.review_cycle_updated_at ;;
    description: "Review cycle updated at timestamp"
  }

  dimension: review_cycle_task_id {
    type: string
    sql: ${TABLE}.review_cycle_task_id ;;
    description: "The review cycle tasks ID, primary key"
  }

  dimension: owner_hris_organization_user_id {
    type: string
    sql: ${TABLE}.owner_hris_organization_user_id ;;
    description: "The review cycle tasks, owner hris user ID"
  }

  dimension: review_cycle_task_type {
    type: string
    sql: ${TABLE}.review_cycle_task_type ;;
    description: "The type of review task"
  }

  dimension_group: review_cycle_task_created_at {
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
    sql: ${TABLE}.review_cycle_task_created_at ;;
    description: "The review cycle tasks created at timestamp"
  }

  dimension_group: review_cycle_task_updated_at {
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
    sql: ${TABLE}.review_cycle_task_updated_at ;;
    description: "The date the review cycle task was updated"
  }

  dimension: is_completed {
    type: yesno
    sql: ${TABLE}.is_completed ;;
    description: "Indicates whether the review cycle is completed"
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
    description: "Timestamp when the review cycle was marked as completed"
  }

  dimension: is_review_cycle_completed {
    type: yesno
    sql: ${TABLE}.is_review_cycle_completed ;;
    description: "Flag showing if all tasks within the review cycle have been completed"
  }

  dimension_group: review_cycle_completed_at {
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
    sql: ${TABLE}.review_cycle_completed_at ;;
    description: "Timestamp when the last task in the review cycle was completed"
  }

#}

##################
#---MEASURES---#
##################

  measure: count_review_cycle_id {
    type: count_distinct
    drill_fields: [detail*]
    sql: ${TABLE}.review_cycle_id ;;
    description: "count of primary identifier for the review cycle"
  }

}
