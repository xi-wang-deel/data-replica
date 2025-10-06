view: dim_floqast_signatures {
  sql_table_name:
   -- if dev -- dev_analytics.finance.dim_floqast_signatures
   -- if prod -- analytics.finance.dim_floqast_signatures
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

  dimension: signature_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.signature_id ;;
    description: "Id of the signature"
  }

  dimension: floqast_checklist_id {
    type: string
    sql: ${TABLE}.floqast_checklist_id ;;
    description: "Id of the checklist signed"
  }

  dimension: floqast_reconciliation_id {
    type: string
    sql: ${TABLE}.floqast_reconciliation_id ;;
    description: "Id of the reconciliation signed"
  }

  dimension: assigned_to {
    type: string
    sql: ${TABLE}.assigned_to ;;
    description: "ID of the assignee - only for checklists"
  }

  dimension: signed_by {
    type: string
    sql: ${TABLE}.signed_by ;;
    description: "Signature signed by"
  }

  dimension: source {
    type: string
    sql: ${TABLE}.source ;;
    description: "Source of the signature, one off: reconciliations or checklists"
  }

  dimension: assigned_group {
    type: string
    sql: ${TABLE}.assigned_group ;;
    description: "Group of assignee"
  }

  dimension_group: due {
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
    description: "Due date of the signature"
  }

  dimension_group: signed {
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
    sql: ${TABLE}.signed_date ;;
    description: "Date of the signature"
  }

  dimension: assigned_to_user {
    type: string
    sql: ${TABLE}.assigned_to_user ;;
    description: "User of the asignee - only for reconciliations"
  }

  dimension: meta_data {
    type: string
    sql: ${TABLE}.meta_data ;;
    description: "Meta data"
  }

  dimension: json {
    type: string
    sql: ${TABLE}.json ;;
    description: "Json of the signature"
  }

#}

}
