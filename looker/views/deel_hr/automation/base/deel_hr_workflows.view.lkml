view: deel_hr_workflows {
  sql_table_name:
   -- if dev -- dev_analytics.deel_hr.deel_hr_workflows
   -- if prod -- analytics.deel_hr.deel_hr_workflows
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO_RABAJOLI' ;;
## Created date:05/30/25;;
## Updated date:05/30/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{
dimension_group: created {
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
    description: "The timestamp when the workflow was created"
  }

  dimension: created_by {
    label: "Created By"
    type: number
    sql: ${TABLE}.created_by ;;
    description: "the user that created the workflow"
  }

  dimension: description {
    label: "Description"
    type: string
    sql: ${TABLE}.description ;;
    description: ""
  }

  dimension: hris_workflow_id {
    primary_key: yes
    label: "Hris Workflow ID"
    type: number
    sql: ${TABLE}.hris_workflow_id ;;
    description: "The Primary Key, this is unique identifier"
  }

  dimension: is_active {
    label: "Is Active"
    type: yesno
    sql: ${TABLE}.is_active ;;
    description: "is the workflow active or not"
  }

  dimension_group: last_triggered {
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
    sql: ${TABLE}.last_triggered_at ;;
    description: "the timestamp of the workflow trigger"
  }

  dimension_group: modified {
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
    sql: ${TABLE}.modified_at ;;
    description: "The timestamp when the workflow was modified"
  }

  dimension: modified_by {
    label: "Modified By"
    type: number
    sql: ${TABLE}.modified_by ;;
    description: "the user that modified the workflow"
  }

  dimension: name {
    label: "Name"
    type: string
    sql: ${TABLE}.name ;;
    description: ""
  }

  dimension_group: next_trigger {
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
    sql: ${TABLE}.next_trigger_at ;;
    description: "the timestamp of the next workflow trigger"
  }

  dimension: oid {
    label: "Oid"
    type: string
    sql: ${TABLE}.oid ;;
    description: ""
  }

  dimension: organization_id {
    label: "Organization ID"
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "the organization that created the workflow"
  }

  dimension_group: workflow_creation_started {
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
    sql: ${TABLE}.workflow_creation_started ;;
    description: "The timestamp when the user started creating the workflow"
  }

  dimension_group: workflow_creation_completed {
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
    sql: ${TABLE}.workflow_creation_completed ;;
    description: "The timestamp when the user completed the creation of the workflow"
  }

  dimension: is_first_organization_workflow {
    type: yesno
    sql: ${TABLE}.is_first_organization_workflow ;;
    description: "whether it is the first workflow created by the organization"
  }

#}
  measure: count {
    type: count
    drill_fields: [name]
  }
}
