view: misclassification_assessments {
  sql_table_name:
    -- if dev -- dev_analytics.shield.misclassification_assessments
    -- if prod -- analytics.shield.misclassification_assessments
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:12/22/23;;
## Updated date:11/18/24;;
## Description:'This model provides details on worker misclassification assessments, including their status, results, and related contract upgrades.';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: misclassification_assessment_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.misclassification_assessment_id ;;
    description: "PK of the table"
  }

  dimension: public_id {
    type: string
    sql: ${TABLE}.public_id ;;
    description: "The public id of the assessment"
  }

  dimension: hris_profile_id {
    type: number
    sql: ${TABLE}.hris_profile_id ;;
    description: "Reference to the HRIS Profile whom the assessment is for"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Reference to the Organization of the worker"
  }

  dimension: assessment_questionnaire_id {
    type: number
    sql: ${TABLE}.assessment_questionnaire_id ;;
    description: "Reference to the questionnaire used to assess the worker"
  }

  dimension: misclassification_assessment_result {
    type: string
    sql: ${TABLE}.misclassification_assessment_result ;;
    description: "The result of the misclassification assessment, the type of worker suggested"
  }

  dimension: assessment_risk {
    type: string
    sql: ${TABLE}.assessment_risk ;;
    description: "Risk assessment based on the misclassification result, where contractors classified as employees pose the highest risk"
  }

  dimension: assessment_status {
    type: string
    sql: ${TABLE}.assessment_status ;;
    description: "The status of the assessment"
  }

  dimension: ai_server_response {
    type: string
    sql: ${TABLE}.ai_server_response ;;
    description: "The response from the AI server"
  }

  dimension: questionnaire_answers {
    type: string
    sql: ${TABLE}.questionnaire_answers ;;
    description: "The answers submitted by the client"
  }

  dimension: assessment_version {
    type: number
    sql: ${TABLE}.assessment_version ;;
    description: "The version of the questionnaire used to assess the worker"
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
    description: "Timestamp of when assessment was created"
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
    description: "Timestamp of when assessment was updated"
  }

  dimension: previous_contract_group {
    type: string
    sql: ${TABLE}.previous_contract_group ;;
    description: "Contract type group of the previous contract"
  }

  dimension: previous_contract_type {
    type: string
    sql: ${TABLE}.previous_contract_type ;;
    description: "Contract type main of the previous contract"
  }

  dimension: new_contract_group {
    type: string
    sql: ${TABLE}.new_contract_group ;;
    description: "Contract type group of the next contract"
  }

  dimension: new_contract_type {
    type: string
    sql: ${TABLE}.new_contract_type ;;
    description: "Contract type main of the next contract"
  }

  dimension: contract_change_path {
    type: string
    sql: ${TABLE}.contract_change_path ;;
    description: "Indicates the transition path from the previous to the new contract type."
  }

  dimension_group: previous_contract_start_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.previous_contract_start_date ;;
    description: "The start date of the previous contract."
  }

  dimension: previous_contract_end_date {
    type: date
    sql: ${TABLE}.previous_contract_end_date ;;
    description: "The end date of the previous contract."
  }

  dimension: new_contract_start_date {
    type: date
    sql: ${TABLE}.new_contract_start_date ;;
    description: "The start date of the new contract."
  }

  dimension_group: new_contract_start_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.new_contract_start_date ;;
    description: "The start date of the new contract."
  }

  dimension: new_contract_end_date {
    type: date
    sql: ${TABLE}.new_contract_end_date ;;
    description: "The end date of the new contract."
  }

  dimension: previous_contract_active_days {
    type: number
    sql: ${TABLE}.previous_contract_active_days ;;
    description: "Duration in days when the previous contract stayed active"
  }

  dimension: new_contract_active_days {
    type: number
    sql: ${TABLE}.new_contract_active_days ;;
    description: "Duration in days when the next contract stayed active"
  }

  dimension: previous_contract_mrr {
    type: string
    sql: ${TABLE}.previous_contract_mrr ;;
    description: "Avg monthly revenue generated by the prev contract"
  }

  dimension: new_contract_mrr {
    type: string
    sql: ${TABLE}.new_contract_mrr ;;
    description: "Avg monthly revenue generated by the next contract"
  }

  dimension: days_to_contract_change_from_assessment {
    type: number
    sql: ${TABLE}.days_to_contract_change_from_assessment ;;
    description: "The number of days between the assessment completed date and the contract change."
  }

  dimension: is_contract_upgraded_within_90_days {
    type: yesno
    sql: ${TABLE}.is_contract_upgraded_within_90_days ;;
    description: "Indicates if a contract upgrade occurred within 90 days of the assessment."
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
