include: "../base/cs_csat.view.lkml"

view: +cs_csat {

##################
#---MEASURES---#
##################

#{

  measure: count_answers {
    description: "Count of answer submitted."
    type: count
    drill_fields: [answer_details*]
  }

  measure: count_surveys {
    description: "Count of surveys submitted."
    type: count_distinct
    sql_distinct_key: ${survey_id} ;;
    sql: ${survey_id} ;;
    drill_fields: [survey_details*]
  }

  measure: avg_answer_value_numeric {
    type: average
    value_format: "0.00"
    sql: ${csat_score} ;;
    drill_fields: [answer_details*]
    link: {label: "Average Score by CSM"      url: "{{ avg_answer_value_by_csm._link }}&sorts=csat_typeform.avg_answer_value_numeric+desc"}
  }

  measure: avg_answer_value_by_csm {
    drill_fields: [dim_salesforce_user.user_name, count_surveys, count_answers, avg_answer_value_numeric]
    hidden:yes
    sql: 1=1 ;;
  }

#}

##################
#------SETS------#
##################

#
  set: answer_details {
    fields: [survey_id, organization_id, organization.company_name, person_id, dim_salesforce_user.user_name, question_category, csat_score, submitted_at_date]
  }

  set: survey_details {
    fields: [survey_id, organization_id, organization.company_name, person_id, dim_salesforce_user.user_name, submitted_at_date, count_answers]
  }
  }
