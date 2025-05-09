view: fact_ops_workload_tasks {
  sql_table_name:
   -- if dev -- dev_analytics.ops.fact_ops_workload_tasks
   -- if prod -- analytics.ops.fact_ops_workload_tasks
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH_WEBB' ;;
## Created date:04/17/25;;
## Updated date:04/17/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: task_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.task_id ;;
    description: "Unique idenfier for the task, relevant to the task type"
    link: {
      url:
      "{% if task_id_type._value == 'ticket_id' %}
        https://letsdeel.zendesk.com/agent/tickets/{{ task_id._value }}
      {% elsif task_id_type._value == 'issue_key' %}
        https://letsdeel.atlassian.net/browse/{{ task_id._value }}
      {% elsif task_id_type._value == 'workbench_task_id' %}
        https://admin.deel.network/ops-workbench/{{ task_id._value }}
      {% elsif task_id_type._value == 'case_id' %}
        https://admin.deel.network/mobility/case-management/cases/{{ task_id._value }}
      {% elsif task_id_type._value == 'contract_oid' %}
        https://admin.deel.network/contracts/{{ task_id._value }}
      {% else %}
        {{ task_id._value }}
      {% endif %}"
      label: "View Task"
    }
  }

  dimension: unique_key {
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique idenfier for the model"
  }

  dimension: task_id_type {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.task_id_type ;;
    description: "Type of ID that the task id refers to eg ticket_id, contract_id"
  }

  dimension: tool {
    group_label: "Task"
    type: string
    sql: ${TABLE}.tool ;;
    description: "The tool where the task is sourced from; jira, zendesk, workbench or admin"
  }

  dimension: team {
    group_label: "Team"
    type: string
    sql: ${TABLE}.team ;;
    description: "The team that carries out the task"
  }

  dimension: operational_unit {
    group_label: "Team"
    type: string
    sql: ${TABLE}.operational_unit ;;
    description: "The Operational Unit linked to the task. This is normally the same as team, however it can differ for GSC."
  }

  dimension: task_type {
    group_label: "Task"
    type: string
    sql: ${TABLE}.task_type ;;
    description: "Type of the task, specific to each tool"
  }

  dimension: task_subtype {
    group_label: "Task"
    type: string
    sql: ${TABLE}.task_subtype ;;
    description: "Subtype of the task, specific to each task type"
  }

  dimension: duration_hours {
    group_label: "Duration"
    group_item_label: "Hours"
    type: number
    sql: ${TABLE}.duration_hours ;;
    description: "Time taken for the task to be completed in hours. This isn't necessarily the time between created and completed as it may have been paused."
  }

  dimension_group: started_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
    ]
    sql: ${TABLE}.started_at ;;
    description: "Timestamp when the task was started"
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
    description: "Timestamp when the task was completed"
  }

#}

}
