view: misclassification_assessments {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_shield.misclassification_assessments
    -- if prod -- analytics.dbt_deel_shield.misclassification_assessments
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:12/22/23;;
## Updated date:12/22/23;;
## Description:'Views of misclassification assessments. This table is unique by hris_profile_id and organization_id ( this means same assessment id can be updated over time)';;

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
    description: ""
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
