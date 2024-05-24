include: "/looker/views/dbt_mobility/base/deel_mobility_ai_document_reviews.view.lkml"
view: +deel_mobility_ai_document_reviews {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [document_review_ai_id,
            document_id,
            status,
            was_approved_by_ai,
            created_at_date,
            number_of_attempts]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

  dimension: has_had_more_than_three_attempts {
    type: yesno
    sql: ${number_of_attempts} > 2;;
    description: "Boolean for if the document was checked more than 3 times by AI"
  }


#}

#######################
#  CUSTOM MEASURES  #
#######################

#{

  measure: number_rejected_documents {
    type: count_distinct
    sql: case when ${status} = 'REJECTED' then ${document_review_ai_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of documents that were rejected by an agent after the AI went through the document"
  }

  measure: number_accepted_documents {
    type: count_distinct
    sql: case when ${status} = 'ACCEPTED' then ${document_review_ai_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of documents that were accepted by an agent after the AI went through the document"
  }

  measure: average_number_of_attempts {
    type: average
    sql: ${number_of_attempts} ;;
    drill_fields: [detail*]
    description: "Measure for the average number of attempts users had going through AI"
  }

  measure: number_correct_ai_decision {
    type: count_distinct
    sql: case when ${ai_result} = 'Correct' then ${document_review_ai_id} end ;;
    drill_fields: [detail*]
    description: "Number of times AI was correct"
  }

  measure: number_incorrect_ai_decision {
    type: count_distinct
    sql: case when ${ai_result} = 'Incorrect' then ${document_review_ai_id} end ;;
    drill_fields: [detail*]
    description: "Number of times AI was incorrect"
  }

}
