include: "../base/gong_user_activities.view.lkml"

view:  +gong_user_activities {

########################
#------DIMENSIONS------#
########################


######################
#------MEASURES------#
######################

#{

  measure: count_of_conversations_listened {
    label: "Calls Listened"
    type: count_distinct
    sql: ${conversation_key} ;;
    description: "Total conversations the user listened."
    drill_fields: [activity_timeline_success_tracking_detail*]
    filters: [activity_type: "listened_to_call"]
  }

  measure: count_of_conversations_feedback_given {
    label: "Calls with feedback given"
    type: count_distinct
    sql: ${conversation_key} ;;
    description: "Total conversations where the user gave feedback."
    drill_fields: [activity_timeline_success_tracking_detail*]
    filters: [activity_type: "gave_feedback"]
  }

  measure: count_of_conversations_feedback_received {
    label: "Calls with feedback received"
    type: count_distinct
    sql: ${conversation_key} ;;
    description: "Total conversations where the user received feedback."
    drill_fields: [activity_timeline_success_tracking_detail*]
    filters: [activity_type: "received_feedback"]
  }

  measure: count_of_conversations_feedback_requested {
    label: "Calls with feedback requested"
    type: count_distinct
    sql: ${conversation_key} ;;
    description: "Total conversations where the user requested feedback."
    drill_fields: [activity_timeline_success_tracking_detail*]
    filters: [activity_type: "requested_feedback"]
  }

  measure: count_of_conversations_comments_given {
    label: "Calls with comments given"
    type: count_distinct
    sql: ${conversation_key} ;;
    description: "Total conversations where the user gave a comment."
    drill_fields: [activity_timeline_success_tracking_detail*]
    filters: [activity_type: "gave_comment"]
  }

  measure: count_of_conversations_comments_received {
    label: "Calls with comments received"
    type: count_distinct
    sql: ${conversation_key} ;;
    description: "Total conversations where the user received a comment."
    drill_fields: [activity_timeline_success_tracking_detail*]
    filters: [activity_type: "received_comment"]
  }

  measure: count_of_conversations_filled_scorecard {
    label: "Calls with scorecards filled"
    type: count_distinct
    sql: ${conversation_key} ;;
    description: "Total conversations where the user filled out a scorecard."
    drill_fields: [activity_timeline_success_tracking_detail*]
    filters: [activity_type: "filled_scorecard"]
  }

  measure: count_of_conversations_received_scorecard {
    label: "Calls with scorecards received"
    type: count_distinct
    sql: ${conversation_key} ;;
    description: "Total conversations where the user received a scorecard."
    drill_fields: [activity_timeline_success_tracking_detail*]
    filters: [activity_type: "received_scorecard"]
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
      gainsight_activity_timeline.gong_link,
      activity__date,
      gainsight_activity_timeline.created_date,
      gainsight_activity_timeline.subject,
      gainsight_activity_timeline.duration_in_mins,
      gainsight_activity_timeline.type_name,
      gainsight_activity_timeline.external_participants_enriched,
      gainsight_activity_timeline.internal_participants
    ]
  }

#}

}
