view: fact_ops_workbench_task_notes {
  sql_table_name:
   -- if dev -- dev_analytics.ops_workbench.fact_ops_workbench_task_notes
   -- if prod -- analytics.ops_workbench.fact_ops_workbench_task_notes
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LUIZ_BRITO' ;;
## Created date:04/09/25;;
## Updated date:04/09/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: task_note_id {
    type: string
    sql: ${TABLE}.task_note_id ;;
    description: "ID of the Ops Workbench task note."
  }

  dimension: task_id {
    type: string
    sql: ${TABLE}.task_id ;;
    description: "ID of the task associated with the note."
  }

  dimension: created_by_user_id {
    type: number
    sql: ${TABLE}.created_by_user_id ;;
    description: "User ID that created the note."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "ID of the organization associated with the note."
  }

  dimension: task_note {
    type: string
    sql: ${TABLE}.task_note ;;
    description: "The note for the task, written by the user."
  }

  dimension_group: task_note_created_at {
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
    sql: ${TABLE}.task_note_created_at ;;
    description: "Timestamp when the note was created."
  }

  dimension_group: task_note_updated_at {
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
    sql: ${TABLE}.task_note_updated_at ;;
    description: "Timestamp when the last time the note was updated."
  }

#}

}
