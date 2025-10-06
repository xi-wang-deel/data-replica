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
      {% elsif task_id_type._value == 'workbench_process_id' %}
      https://admin.deel.network/ops-workbench-processes/{{ task_id._value }}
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

  dimension: tool_assignee_id {
    group_label: "Assignee"
    type: string
    sql: ${TABLE}.tool_assignee_id ;;
    description: "Unique ID of the current assignee as defined in the tool (eg for Zendesk tasks, its the zendesk ID)"
  }

  dimension: deel_user_assignee_id {
    group_label: "Assignee"
    type: string
    sql: ${TABLE}.deel_user_assignee_id ;;
    description: "Unique Deel User ID of the current assignee"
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

  dimension: country_code {
    group_label: "Task"
    type: string
    sql: ${TABLE}.country_code ;;
    description: "2 letter country code of the country that this task was carried out for"
  }

  dimension: assignee_email {
    group_label: "Assignee"
    type: string
    sql: ${TABLE}.assignee_email ;;
    description: "Work email of the current assignee"
  }

  dimension: tool_status {
    group_label: "Status"
    type: string
    sql: ${TABLE}.tool_status ;;
    description: "Status of the task as shown in the tool, eg for Zendesk tasks, ticket status in ZD"
  }

  dimension: time_to_complete_calendar_seconds {
    hidden: yes
    group_label: "TTC"
    group_item_label: "Seconds"
    type: number
    sql: ${TABLE}.time_to_complete_calendar_seconds ;;
    description: "Time taken for the task to be completed in calendar seconds.
    This is the raw time between the created_at and completed_at timestamp. Null if the task is not yet completed."
  }

  dimension: resolution_time_calendar_seconds {
    hidden: yes
    group_label: "TRT"
    group_item_label: "Calendar Seconds"
    type: number
    sql: ${TABLE}.resolution_time_calendar_seconds ;;
    description: "Time taken for the task to be resolved in calendar seconds.
    This is not necessarily the raw time between created and completed as the resolution time may pause or start later after the task is created.
    Null if the task is not yet completed.
    Including weekends."
  }

  dimension: processing_time_calendar_seconds {
    hidden: yes
    group_label: "TPT"
    group_item_label: "Calendar Seconds"
    type: number
    sql: ${TABLE}.processing_time_calendar_seconds ;;
    description: "Time taken for the task to be processed in calendar seconds. This is the time spent working on the task.
    This is not necessarily the raw time between created and completed as the processing time may pause or start later after the task is created.
    Null if the task is not yet completed.
    Including weekends."
  }

  dimension: resolution_time_business_seconds {
    hidden: yes
    group_label: "TRT"
    group_item_label: "Business Seconds"
    type: number
    sql: ${TABLE}.resolution_time_business_seconds ;;
    description: "Time taken for the task to be resolved in business seconds.
    This is not necessarily the raw time between created and completed as the resolution time may pause or start later after the task is created.
    Null if the task is not yet completed.
    Excluding weekends."
  }

  dimension: processing_time_business_seconds {
    hidden: yes
    group_label: "TPT"
    group_item_label: "Business Seconds"
    type: number
    sql: ${TABLE}.processing_time_business_seconds ;;
    description: "Time taken for the task to be processed in business seconds. This is the time spent working on the task.
    This is not necessarily the raw time between created and completed as the processing time may pause or start later after the task is created.
    Null if the task is not yet completed.
    Excluding weekends."
  }

  dimension: resolution_time_sla_target_seconds {
    hidden: yes
    group_label: "TRT"
    group_item_label: "SLA Target Seconds"
    type: number
    sql: ${TABLE}.resolution_time_sla_target_seconds ;;
    description: "Number of target seconds for the resolution time SLA."
  }

  dimension: processing_time_sla_target_seconds {
    hidden: yes
    group_label: "TPT"
    group_item_label: "SLA Target Seconds"
    type: number
    sql: ${TABLE}.processing_time_sla_target_seconds ;;
    description: "Number of target seconds for the processing time SLA."
  }

  dimension: resolution_time_sla_name {
    group_label: "TRT"
    group_item_label: "SLA Name"
    type: string
    sql: ${TABLE}.resolution_time_sla_name ;;
    description: "Name of the TRT SLA applied"
  }

  dimension: processing_time_sla_name {
    group_label: "TPT"
    group_item_label: "SLA Name"
    type: string
    sql: ${TABLE}.processing_time_sla_name ;;
    description: "Name of the TPT SLA applied"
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
    ]
    sql: ${TABLE}.completed_at ;;
    description: "Timestamp when the task was completed"
  }

  dimension_group: sla_target_at {
    group_label: "OTC"
    type: time
    timeframes: [
      raw,
      time,
      date,
    ]
    sql: ${TABLE}.sla_target_at ;;
    description: "Timestamp when the task SLA is due"
  }

  dimension: is_resolution_time_sla_target_in_business_hours {
    group_label: "TRT"
    group_item_label: "Is SLA Target in Business Hours?"
    type: yesno
    sql: ${TABLE}.is_resolution_time_sla_target_in_business_hours ;;
    description: "Boolean to indicate if the resolution time SLA is measured in business hours. False if measured in calendar hours."
  }

  dimension: is_processing_time_sla_target_in_business_hours {
    group_label: "TPT"
    group_item_label: "Is SLA Target in Business Hours?"
    type: yesno
    sql: ${TABLE}.is_processing_time_sla_target_in_business_hours ;;
    description: "Boolean to indicate if the processing time SLA is measured in business hours. False if measured in calendar hours."
  }

  dimension: is_resolution_time_sla_breached {
    group_label: "TRT"
    group_item_label: "Is SLA Breached?"
    type: yesno
    sql: ${TABLE}.is_resolution_time_sla_breached ;;
    description: "Boolean to indicate if the resolution time SLA was breached."
  }

  dimension: is_processing_time_sla_breached {
    group_label: "TPT"
    group_item_label: "Is SLA Breached?"
    type: yesno
    sql: ${TABLE}.is_processing_time_sla_breached ;;
    description: "Boolean to indicate if the processing time SLA was breached."
  }

  dimension: is_on_time_completion_sla_breached {
    group_label: "OTC"
    group_item_label: "Is SLA Breached?"
    type: yesno
    sql: ${TABLE}.is_on_time_completion_sla_breached ;;
    description: "Boolean to indicate if the task completion time is after the 'SLA Target time'. ie. was the task completed late"
  }

  dimension: was_ai_involved {
    group_label: "AI"
    group_item_label: "Was AI Involved?"
    type: yesno
    sql: ${TABLE}.was_ai_involved ;;
    description: "Boolean to indicate if the AI inputted into the task completion"
  }

  dimension: was_fully_ai_handled {
    group_label: "AI"
    group_item_label: "Was fully AI Handled?"
    type: yesno
    sql: ${TABLE}.was_fully_ai_handled ;;
    description: "Boolean to indicate if the task was completed entirely by AI"
  }

#}

}
