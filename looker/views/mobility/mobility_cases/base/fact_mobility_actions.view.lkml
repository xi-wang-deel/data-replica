view: fact_mobility_actions {
  sql_table_name:
   -- if dev -- dev_analytics.mobility.fact_mobility_actions
   -- if prod -- analytics.mobility.fact_mobility_actions
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:12/26/24;;
## Updated date:12/26/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: action_id {
    type: string
    sql: ${TABLE}.action_id ;;
    primary_key: yes
    description: "The ID of the action"
  }

  dimension: process_id {
    type: string
    sql: ${TABLE}.process_id ;;
    description: "The ID of the process"
  }

  dimension: user_type {
    type: string
    sql: ${TABLE}.user_type ;;
    description: "The type of user: applicant, client"
  }

  dimension: action_type {
    type: string
    sql: ${TABLE}.action_type ;;
    description: "The type of action"
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "Form name"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.name ;;
    description: "Form type"
  }

  dimension: submitted_by {
    type: string
    sql: ${TABLE}.submitted_by ;;
    description: "Who submitted the form"
  }

  dimension: has_ai_decision {
    type: yesno
    sql: ${TABLE}.has_ai_decision ;;
    description: "Boolean to show if the review has an AI decision"
  }

  dimension: is_optional {
    type: yesno
    sql: ${TABLE}.is_optional ;;
    description: "Boolean to show if the action is optional or not"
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
    description: "The created at timestamp"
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
    description: "The updated at timestamp"
  }

  dimension_group: due_date {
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
    sql: ${TABLE}.due_date ;;
    description: "The due date timestamp of the action"
  }

  dimension: meta_data {
    type: string
    sql: ${TABLE}.meta_data ;;
    description: "Meta data including the country and name of action"
  }

  dimension: is_overdue {
    type: yesno
    sql: ${due_date_raw} < current_timestamp ;;
  }

  dimension: hours_in_overdue {
    type: number
    sql: datediff('hours', ${due_date_raw}, current_timestamp) ;;
  }

#}

}
