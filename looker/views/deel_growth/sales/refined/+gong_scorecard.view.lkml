include: "../base/gong_scorecard.view.lkml"

view:  +gong_scorecard {

########################
#------DIMENSIONS------#
########################


######################
#------MEASURES------#
######################

#{

  measure: count_of_scorecards {
    label: "Count Conversations with Scorecards"
    type: count_distinct
    sql: ${conversation_key} ;;
    description: "Total conversations with scorecards."
    drill_fields: [activity_timeline_success_tracking_detail*]
  }

  measure: average_scorecard_score {
    label: "Average score"
    type: average
    sql: ${answer_score} ;;
    description: "Average score given in scorecard."
    drill_fields: [scorecard_detail*]
  }

#}

######################
#--------SETS--------#
######################

#{

  set: activity_timeline_success_tracking_detail {
    fields: [
      dim_organization.organization_id,
      dim_organization.company_name,
      gainsight_activity_timeline.created_date,
      scorecard_giver_name,
      scorecard_receiver_name,
      average_scorecard_score,
      gainsight_activity_timeline.subject,
      gainsight_activity_timeline.duration_in_mins
    ]
  }

  set: scorecard_detail {
    fields: [
      scorecard_giver_name,
      scorecard_receiver_name,
      scorecard_name,
      question_text,
      answer_score,
      answer_text
    ]
  }

#}

}
