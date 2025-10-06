include: "../base/fact_intryc_questions_scores.view.lkml"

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

  measure: aggregated_question_comments {
    group_label: "1 - Questions Details"
    label: "Aggregated Question Comments"
    type: string
    sql: listagg(${question_comment}, '\n\n') within group (order by ${question_comment}) ;;
    html: <div style='white-space: pre-wrap; word-wrap: break-word; text-align: left;'>{{ value }}</div> ;;
    description: "Aggregates all question comments with line breaks and text wrapping."
  }
#}

}
