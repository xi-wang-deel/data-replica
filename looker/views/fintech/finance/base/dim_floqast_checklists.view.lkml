view: dim_floqast_checklists {
  sql_table_name:
   -- if dev -- dev_analytics.finance.dim_floqast_checklists
   -- if prod -- analytics.finance.dim_floqast_checklists
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:08/12/25;;
## Updated date:08/12/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: floqast_checklist_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.floqast_checklist_id ;;
    description: "Id of checklist"
  }

  dimension: entity_id {
    type: string
    sql: ${TABLE}.entity_id ;;
    description: "alphanumeric entity id"
  }

  dimension: template_id {
    type: string
    sql: ${TABLE}.template_id ;;
    description: "Template Id of checklist"
  }

  dimension: folder_id {
    type: string
    sql: ${TABLE}.folder_id ;;
    description: "Id of the folder"
  }

  dimension: description {
    type: string
    sql: ${TABLE}.description ;;
    description: "Description of item"
  }

  dimension: _audit_created_by {
    type: string
    sql: ${TABLE}._audit_created_by ;;
    description: "audit created assignee"
  }

  dimension: tags {
    type: string
    sql: ${TABLE}.tags ;;
    description: "Name of tag"
  }

  dimension: has_reviewer_signature {
    type: yesno
    sql: ${TABLE}.has_reviewer_signature ;;
    description: "Boolean indicating if the checklist has a reviewer signature"
  }

  dimension: has_preparer_signature {
    type: yesno
    sql: ${TABLE}.has_preparer_signature ;;
    description: "Boolean indicating if the checklist has an owner signature"
  }

  dimension: has_both_signature {
    type: yesno
    sql: ${TABLE}.has_both_signature ;;
    description: "Boolean indicating if the checklist has both owner and reviewer signatures"
  }

  dimension: has_reviewer_assigned {
    type: yesno
    sql: ${TABLE}.has_reviewer_assigned ;;
    description: "Boolean indicating if a reviewer has been assigned to the checklist"
  }

  dimension: has_preparer_assigned {
    type: yesno
    sql: ${TABLE}.has_preparer_assigned ;;
    description: "Boolean indicating if a preparer has been assigned to the checklist"
  }

  dimension: signature_status {
    type: string
    sql: ${TABLE}.signature_status ;;
    description: "Status of the signature"
  }

  dimension: folder_name {
    type: string
    sql: ${TABLE}.folder_name ;;
    description: "Folter name"
  }

  dimension: entity_name {
    type: string
    sql: ${TABLE}.entity_name ;;
    description: "Name of the entity, parsed from the entity json"
  }

  dimension: workflow_name {
    type: string
    sql: ${TABLE}.workflow_name ;;
    description: "Name of the workflow, parsex from the entity json"
  }

  dimension_group: period {
    type: time
    sql: ${TABLE}.period_date ;;
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    description: "Period audited"
  }

  dimension_group: _audit_created {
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
    sql: ${TABLE}._audit_created_date ;;
    description: "created_at audit date"
  }

  dimension: period_json {
    type: string
    sql: ${TABLE}.period_json ;;
    description: "Period json"
  }

  dimension: folder_json {
    type: string
    sql: ${TABLE}.folder_json ;;
    description: "Name of folder json"
  }

  dimension: signatures_json {
    type: string
    sql: ${TABLE}.signatures_json ;;
    description: "Array of objects : group , due date frequency, offset value , due date timstamp, assignee & estimated completion time"
  }

#}

}
