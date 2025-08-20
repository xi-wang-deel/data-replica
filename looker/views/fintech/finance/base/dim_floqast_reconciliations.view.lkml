view: dim_floqast_reconciliations {
  sql_table_name:
   -- if dev -- dev_analytics.finance.dim_floqast_reconciliations
   -- if prod -- analytics.finance.dim_floqast_reconciliations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:08/13/25;;
## Updated date:08/13/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: floqast_reconciliation_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.floqast_reconciliation_id ;;
    description: "The ID of the reconciliation item"
  }

  dimension: template_id {
    type: string
    sql: ${TABLE}.template_id ;;
    description: "Template Id of reconciliation"
  }

  dimension: folder_id {
    type: string
    sql: ${TABLE}.folder_id ;;
    description: "Id of the folder parsed from the folder json"
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "Name of reconciliation"
  }

  dimension: currency_code {
    type: string
    sql: ${TABLE}.currency_code ;;
    description: "Currency code of the reconciliation, parsed from the folder json"
  }

  dimension: tags {
    type: string
    sql: ${TABLE}.tags ;;
    description: "Name of tag"
  }

  dimension: accounts {
    type: string
    sql: ${TABLE}.accounts ;;
    description: "Accounts is only used if the type is GROUPED. Otherwise, it is an empty array"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "Enum 'SINGLE' 'GROUPED'"
  }

  dimension: folder_name {
    type: string
    sql: ${TABLE}.folder_name ;;
    description: "Name of the folder, parsed from the folder json"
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

  dimension: journal_source {
    type: string
    sql: ${TABLE}.journal_source ;;
    description: "Indicates whether the reconciliation uses general ledger or subledger balance to reconcile Enum 'GENERAL_LEDGER', 'SUB_LEDGER'"
  }

  dimension: _audit_created_by {
    type: string
    sql: ${TABLE}._audit_created_by ;;
    description: "created by assignee"
  }

  dimension: gl_balance {
    type: number
    sql: ${TABLE}.gl_balance ;;
    description: "Balance per general ledger provider"
  }

  dimension: has_reviewer_signature {
    type: yesno
    sql: ${TABLE}.has_reviewer_signature ;;
    description: "Indicates if the reconciliation has the reviewer signature"
  }

  dimension: has_preparer_signature {
    type: yesno
    sql: ${TABLE}.has_preparer_signature ;;
    description: "Indicates if the reconciliation has the preparer signature"
  }

  dimension: has_both_signature {
    type: yesno
    sql: ${TABLE}.has_both_signature ;;
    description: "Indicates if the reconciliation has both signature - preparer and reviewer"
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

  dimension: updated_at {
    type: string
    sql: ${TABLE}.updated_at ;;
    description: "Date when reconciliation was last updated"
  }

  dimension: currency_json {
    type: string
    sql: ${TABLE}.currency_json ;;
    description: "Currency code"
  }

  dimension: period_json {
    type: string
    sql: ${TABLE}.period_json ;;
    description: "Month of period"
  }

  dimension: folder_json {
    type: string
    sql: ${TABLE}.folder_json ;;
    description: "Id/name of folder"
  }

  dimension: gl_json {
    type: string
    sql: ${TABLE}.gl_json ;;
    description: "Internal id of general ledger"
  }

  dimension: signatures_json {
    type: string
    sql: ${TABLE}.signatures_json ;;
    description: "Signature json containing all signatures for the reconciliation"
  }

  dimension: entity_json {
    type: string
    sql: ${TABLE}.entity_json ;;
    description: "Id of entity"
  }

#}

}
