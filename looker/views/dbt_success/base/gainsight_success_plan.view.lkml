view: gainsight_success_plan {
  sql_table_name: dbt_success.gainsight_success_plan ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'TREVOR_PAHIGIAN' ;;
## Created date:11/08/23;;
## Updated date:11/08/23;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      success_plan_id,
      success_plan_name,
      success_plan_status,
      success_plan_type,
      due_date,
      is_overdue,
      created_date
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: success_plan_id {
    group_label: "Success Plan Dimensions"
    primary_key: yes
    type: string
    sql: ${TABLE}.success_plan_id ;;
    description: "GS unique ID for the success plan object"
  }

  dimension: creator_id {
    hidden: yes
    type: string
    sql: ${TABLE}.creator_id ;;
    description: "GS User ID for the user that created the success plan"
  }

  dimension: owner_id {
    hidden: yes
    type: string
    sql: ${TABLE}.owner_id ;;
    description: "GS User ID for the user that owns the success plan"
  }

  dimension: success_plan_type_id {
    hidden: yes
    type: string
    sql: ${TABLE}.success_plan_type_id ;;
    description: "GS type ID for the success plan"
  }

  dimension: company_id {
    hidden: yes
    type: string
    sql: ${TABLE}.company_id ;;
    description: "GS company ID associated with the success plan"
  }

  dimension: status_id {
    hidden: yes
    type: string
    sql: ${TABLE}.status_id ;;
    description: "GS status ID associated with the success plan"
  }

  dimension: success_plan_name {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.success_plan_name ;;
    description: "Name of the success plan in Gainsight"
  }

  dimension: success_plan_type {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.success_plan_type ;;
    description: "Value selected for the Success Plan type          "
  }

  dimension: success_plan_status {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.success_plan_status ;;
    description: "Value selected for the Success Plan status"
  }

  dimension: closed_won_objective_count {
    group_label: "Success Plan Count Dimensions"
    type: number
    sql: ${TABLE}.closed_won_objective_count ;;
    description: "The number of objectives of status Closed Won in a success plan"
  }

  dimension: open_objective_count {
    group_label: "Success Plan Count Dimensions"
    type: number
    sql: ${TABLE}.open_objective_count ;;
    description: "The number of objectives currently in an ‘Open’ state in a success plan"
  }

  dimension: closed_lost_objective_count {
    group_label: "Success Plan Count Dimensions"
    type: number
    sql: ${TABLE}.closed_lost_objective_count ;;
    description: "The number of objectives of status Closed Lost in a success plan"
  }

  dimension: open_task_count {
    group_label: "Success Plan Count Dimensions"
    type: number
    sql: ${TABLE}.open_task_count ;;
    description: "The number of Tasks currently in an ‘Open’ state in a success plan (Open tasks from all objectives in a success plan)."
  }

  dimension: total_objective_count {
    group_label: "Success Plan Count Dimensions"
    type: number
    sql: ${TABLE}.total_objective_count ;;
    description: "The total number of objectives in a success plan (Open Objective count + Closed Lost Objective Count + Closed Won Objective Count)."
  }

  dimension: closed_task_count {
    group_label: "Success Plan Count Dimensions"
    type: number
    sql: ${TABLE}.closed_task_count ;;
    description: "The number of Tasks that are closed in a success plan (Closed tasks from all objectives in a success plan)"
  }

  dimension: is_overdue {
    group_label: "Success Plan Booleans"
    type: yesno
    sql: ${TABLE}.is_overdue ;;
    description: "Flag that indicates whether a success plan is past the due date (True/False)."
  }

  dimension: start_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.start_date ;;
    description: "The date that the success plan actually started"
  }

  dimension: closed_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.closed_date ;;
    description: "The date that the success plan closed date"
  }

  dimension: due_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.due_date ;;
    description: "The due date of a success plan"
  }

  dimension_group: created {
    group_label: "Success Plan Dates"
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
    description: "Timestamp of creation for the success plan"
  }

  dimension: updated_at {
    group_label: "Success Plan Dates"
    type: date_time
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp that the success plan records was last updated"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_sucess_plan {
    hidden: no
    type: count
    drill_fields: [detail*]
  }


#}

}
