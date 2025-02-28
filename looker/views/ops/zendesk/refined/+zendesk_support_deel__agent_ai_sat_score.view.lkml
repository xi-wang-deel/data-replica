include: "../base/zendesk_support_deel__agent_ai_sat_score.view.lkml"

view: +zendesk_support_deel__agent_ai_sat_score {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:02/27/25;;
## Updated date:02/27/25;;
## Description:'Extends Base View'

#}

#####################
#---PARAMETERS---#
#####################

#{

  parameter: ai_sat_score_threshold {
    label: "AI SAT Score Threshold"
    group_label: "Parameters"
    type: number
    default_value: "3"
    description: "Filter to show only tickets with a SAT score above this threshold."
  }

#}

##################
#---SETS---#
##################

#{

  set: ai_analysis_fields {
    fields: [deel_ai_conversation_id, ticket_id, customer_sentiment_reasoning, agent_communication_reasoning, resolution_reasoning, operational_metrics_reasoning, final_sat_score, csat_agent_email, agent_csat_score]
  }

#}


##################
#---MEASURES---#
##################


#{


  measure: count_tickets {
    type: count
    description: "Total number of tickets CSAT analyzed by AI."
  }

  measure: avg_final_sat_score {
    label: "AI SAT Score AVG"
    group_label: "2 - AI Analysis"
    type: average
    sql: ${final_sat_score} ;;
    description: "Average AI SAT score."
  }

  measure: avg_agent_csat_score {
    label: "End-User CSAT Score AVG"
    group_label: "3 - ZD End-User CSAT"
    type: average
    sql: ${agent_csat_score} ;;
    description: "Average End-user CSAT score for agents."
  }

  measure: low_sat_tickets {
    label: "AI SAT Score below threshold Count"
    group_label: "2 - AI Analysis"
    type: number
    sql: COUNT(CASE WHEN ${final_sat_score} < {% parameter ai_sat_score_threshold %} THEN 1 END);;
    description: "Count of tickets where the AI SAT score is below the defined threshold in the paraemter."
  }

  measure: low_sat_tickets_percentage {
    label: "AI SAT Score below threshold % "
    group_label: "2 - AI Analysis"
    type: number
    sql: (COUNT(CASE WHEN ${final_sat_score} < {% parameter ai_sat_score_threshold %} THEN 1 END) / NULLIF(${count_tickets}, 0));;
    value_format: "0.0%"
    description: "Percentage of tickets where the AI SAT score is below the threshold."
  }

  measure: avg_customer_sentiment_score {
    label: "AI SAT Sentiment Score AVG"
    group_label: "2 - AI Analysis"
    type: average
    sql: ${customer_sentiment_score} ;;
    description: "Average Customer Sentiment Score."
  }

  measure: avg_agent_communication_score {
    label: "AI SAT Communication Score AVG"
    group_label: "2 - AI Analysis"
    type: average
    sql: ${agent_communication_score} ;;
    description: "Average Agent Communication Score."
  }

  measure: avg_resolution_score {
    label: "AI SAT Resolution Score AVG"
    group_label: "2 - AI Analysis"
    type: average
    sql: ${resolution_score} ;;
    description: "Average Resolution Score."
  }

  measure: avg_operational_metrics_score {
    label: "AI SAT Operational Metrics Score AVG"
    group_label: "2 - AI Analysis"
    type: average
    sql: ${operational_metrics_score} ;;
    description: "Average Operational Metrics Score."
  }

  measure: sat_score_vs_csat_difference {
    label: "AI SAT vs End-User SAT delta"
    group_label: "4 - AI Vs End-User SAT Comparison"
    type: average
    value_format: "0.0"
    sql: ${final_sat_score} - ${agent_csat_score} ;;
    description: "Difference between AI SAT score and agent CSAT score."
  }


#}


}
