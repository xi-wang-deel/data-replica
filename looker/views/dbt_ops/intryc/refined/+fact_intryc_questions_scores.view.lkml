include: "/looker/views/dbt_ops/intryc/base/fact_intryc_questions_scores.view.lkml"

view: +fact_intryc_questions_scores {
  ##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:08/12/24;;
## Updated date:08/12/24;;
## Description:' Extends questions scores base table ';;

#}

##################
#------SETS------#
##################

#{

  set: question_detail {
    fields: [fact_intryc_evaluations.intryc_ticket_id, fact_intryc_evaluations.zendesk_ticket_id, criterion_name, question_score, question_comment, max_question_score, is_required, is_rating_skipped  ]

  }



#}

########################
#---CUSTOM DIMENSIONS---#
########################


#}

########################
#---CUSTOM MEASURES---#
########################


#{

  measure: avg_score_per_question {
    label: "Score Avg"
    group_label: "Score"
    type: average
    precision: 2
    value_format: "0.0"
    sql: ${question_score};;
    drill_fields: [question_detail*]
  }

#}



  }
