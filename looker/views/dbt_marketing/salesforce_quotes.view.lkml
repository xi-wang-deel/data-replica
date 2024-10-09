view: salesforce_quotes {
  sql_table_name:
   -- if dev -- dev_analytics.salesforce.salesforce_quotes
   -- if prod -- analytics.salesforce.salesforce_quotes
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PETTER_PREMBERG' ;;
## Created date:10/08/24;;
## Updated date:10/08/24;;
## Description:None;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: quote_id {
    group_label: "Quote Details"
    type: string
    sql: ${TABLE}.quote_id ;;
    description: ""
  }

  dimension: opportunity_id {
    type: string
    sql: ${TABLE}.opportunity_id ;;
    description: ""
  }

  dimension: quote_number {
    type: string
    sql: ${TABLE}.quote_number ;;
    description: ""
  }

  dimension: quote_owner_id {
    group_label: "Quote Details"
    type: string
    sql: ${TABLE}.quote_owner_id ;;
    description: ""
  }

  dimension: dealhub_workflow_id {
    group_label: "DealHub Approval Workflows"
    type: string
    sql: ${TABLE}.dealhub_workflow_id ;;
    description: ""
  }

  dimension: dealhub_workflow_user_id {
    group_label: "DealHub Approval Workflows"
    type: string
    sql: ${TABLE}.dealhub_workflow_user_id ;;
    description: ""
  }

  dimension: quote_name {
    type: string
    sql: ${TABLE}.quote_name ;;
    description: ""
  }

  dimension: quote_status {
    type: string
    sql: ${TABLE}.quote_status ;;
    description: ""
  }

  dimension: quote_agreement_term {
    group_label: "Quote Details"
    type: string
    sql: ${TABLE}.quote_agreement_term ;;
    description: ""
  }

  dimension: discount_justification {
    group_label: "Quote Details"
    type: string
    sql: ${TABLE}.discount_justification ;;
    description: ""
  }

  dimension: discount_rationale {
    group_label: "Quote Details"
    type: string
    sql: ${TABLE}.discount_rationale ;;
    description: ""
  }

  dimension: deal_type {
    group_label: "Quote Details"
    type: string
    sql: ${TABLE}.deal_type ;;
    description: ""
  }

  dimension: quote_payment_frequency {
    group_label: "Quote Details"
    type: string
    sql: ${TABLE}.quote_payment_frequency ;;
    description: ""
  }

  dimension: quote_payment_term {
    group_label: "Quote Details"
    type: string
    sql: ${TABLE}.quote_payment_term ;;
    description: ""
  }

  dimension: dealhub_workflow_user_name {
    group_label: "DealHub Approval Workflows"
    type: string
    sql: ${TABLE}.dealhub_workflow_user_name ;;
    description: ""
  }

  dimension: dealhub_workflow_comment {
    group_label: "DealHub Approval Workflows"
    type: string
    sql: ${TABLE}.dealhub_workflow_comment ;;
    description: ""
  }

  dimension: dealhub_workflow_reasons {
    group_label: "DealHub Approval Workflows"
    type: string
    sql: ${TABLE}.dealhub_workflow_reasons ;;
    description: ""
  }

  dimension: dealhub_workflow_status {
    group_label: "DealHub Approval Workflows"
    type: string
    sql: ${TABLE}.dealhub_workflow_status ;;
    description: ""
  }

  dimension: auto_approver {
    type: string
    sql: ${TABLE}.auto_approver ;;
    description: ""
  }

  dimension: quote_discount {
    group_label: "Quote Details"
    type: string
    sql: ${TABLE}.quote_discount ;;
    description: ""
  }

  dimension: dealhub_workflow_step {
    group_label: "DealHub Approval Workflows"
    type: string
    sql: ${TABLE}.dealhub_workflow_step ;;
    value_format_name: decimal_0
    description: ""
  }

  dimension: is_syncing {
    type: yesno
    sql: ${TABLE}.is_syncing ;;
    description: ""
  }

  dimension: quote_start_date {
    group_label: "Quote Details"
    type: date
    sql: ${TABLE}.quote_start_date ;;
    description: ""
  }

  dimension: quote_end_date {
    group_label: "Quote Details"
    type: date
    sql: ${TABLE}.quote_end_date ;;
    description: ""
  }

  dimension_group: quote_created {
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
    sql: ${TABLE}.quote_created_at ;;
    description: ""
  }

  dimension_group: quote_last_modified {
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
    sql: ${TABLE}.quote_last_modified_at ;;
    description: ""
  }

  dimension_group: dealhub_workflow_created {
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
    sql: ${TABLE}.dealhub_workflow_created_at ;;
    description: ""
  }

  dimension_group: dealhub_workflow_status_changed {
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
    sql: ${TABLE}.dealhub_workflow_status_changed_at ;;
    description: ""
  }

  dimension_group: first_manual_decision {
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
    sql: ${TABLE}.first_manual_decision_at ;;
    description: ""
  }

  dimension_group: final_manual_decision {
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
    sql: ${TABLE}.final_manual_decision_at ;;
    description: ""
  }

  dimension: has_approval_workflow {
    type: yesno
    sql: ${TABLE}.has_approval_workflow ;;
    description: ""
  }

  dimension: has_automated_workflow {
    type: yesno
    sql: ${TABLE}.has_automated_workflow ;;
    description: ""
  }

  dimension: final_manual_decision_date_group {
    type: string
    sql:
      case
        when ${final_manual_decision_date} = current_date then 'Today'
        when ${final_manual_decision_date} between current_date - 7 and current_date - 1 then 'Last 7 Days'
        when ${final_manual_decision_date} between current_date - 14 and current_date - 8 then 'Previous 7 Days'
      else 'Outside Last 14 Days' end ;;
  }

  dimension: first_manual_decision_date_group {
    type: string
    sql:
      case
        when ${first_manual_decision_date} = current_date then 'Today'
        when ${first_manual_decision_date} between current_date - 7 and current_date - 1 then 'Last 7 Days'
        when ${first_manual_decision_date} between current_date - 14 and current_date - 8 then 'Previous 7 Days'
      else 'Outside Last 14 Days' end ;;
  }

  dimension: quote_created_date_group {
    type: string
    sql:
      case
        when ${quote_created_date} = current_date then 'Today'
        when ${quote_created_date} between current_date - 7 and current_date - 1 then 'Last 7 Days'
        when ${quote_created_date} between current_date - 14 and current_date - 8 then 'Previous 7 Days'
      else 'Outside Last 14 Days' end ;;
  }

  measure: num_quotes {
    type: count_distinct
    sql: ${quote_id} ;;
    drill_fields: [drill_set*]
  }

  measure: num_quotes_approved {
    type: count_distinct
    sql: ${quote_id} ;;
    filters: [
      quote_status: "Approved, Won"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_quotes_rejected {
    type: count_distinct
    sql: ${quote_id} ;;
    filters: [
      quote_status: "Rejected"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_quotes_manually_reviewed {
    type: count_distinct
    sql: ${quote_id} ;;
    filters: [
      has_approval_workflow: "Yes"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_quotes_manually_approved {
    type: count_distinct
    sql: ${quote_id} ;;
    filters: [
      has_approval_workflow: "Yes",
      quote_status: "Approved, Won"
    ]
    drill_fields: [drill_set*]
  }

  measure: num_workflow_quotes_auto_approved {
    type: count_distinct
    sql: ${quote_id} ;;
    filters: [
      has_automated_workflow: "Yes",
      quote_status: "Approved, Won"
    ]
    drill_fields: [drill_set*]
  }

  measure: avg_hours_to_first_manual_decision {
    type: average
    sql: datediff('hours', ${quote_created_raw}, ${first_manual_decision_raw}) ;;
    value_format_name: decimal_1
    drill_fields: [drill_set*]
  }

  measure: avg_hours_to_final_manual_decision {
    type: average
    sql: datediff('hours', ${quote_created_raw}, ${final_manual_decision_raw}) ;;
    value_format_name: decimal_1
    drill_fields: [drill_set*]
  }

  measure: approval_rate {
    type: number
    sql: ${num_quotes_approved} / ${num_quotes}  ;;
    value_format_name: percent_1
    drill_fields: [drill_set*]
  }

  measure: manual_approval_rate {
    type: number
    sql: ${num_quotes_manually_approved} / ${num_quotes}  ;;
    value_format_name: percent_1
    drill_fields: [drill_set*]
  }

  set: drill_set {
    fields: [quote_number, quote_name, quote_created_time, dealhub_workflow_status_changed_time, dealhub_workflow_step, dealhub_workflow_user_name, dealhub_workflow_status, ]
  }
#}

  ##############
  #--MEASURES--#
  ##############
#{
#conversions{
  measure: count {
    type: count
  }


}
