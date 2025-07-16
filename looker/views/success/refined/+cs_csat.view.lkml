include: "../base/cs_csat.view.lkml"

view: +cs_csat {

##################
#---MEASURES---#
##################

#{

  measure: count_answers {
    description: "Count total CSAT responses."
    type: count
    drill_fields: [answer_details*]
  }

  measure: count_high_answers {
    description: "Count high CSAT responses - responses with OBM Score = 4 or 5."
    type: count
    filters: [csat_score: ">=4"]
    drill_fields: [answer_details*]
  }

  measure: csat_grade {
    description: "Overall CSAT grade per team."
    sql: ${count_high_answers} / nullif(${count_answers}, 0);;
    type: number
    filters: [csat_score: ">=4"]
    drill_fields: [answer_details*]
    value_format_name: percent_0
  }

  measure: avg_csat {
    type: average
    value_format: "0.00"
    sql: ${csat_score} ;;
    drill_fields: [answer_details*]
    link: {label: "Average Score by CSM"      url: "{{ avg_answer_value_by_csm._link }}&sorts=csat_typeform.avg_answer_value_numeric+desc"}
  }

  measure: avg_answer_value_by_csm {
    drill_fields: [dim_salesforce_user.user_name, count_answers, count_high_answers, csat_grade, avg_csat]
    hidden:yes
    sql: 1=1 ;;
  }

#}

##################
#------SETS------#
##################

#
  set: answer_details {
    fields: [unique_record_id, survey_id, organization_id, organization.company_name, person_id, dim_salesforce_user.user_name, question_category, csat_score, submitted_at_date]
  }

  set: survey_details {
    fields: [survey_name, survey_title, organization_id, survey_id, organization.company_name, count_answers]
  }
  }
