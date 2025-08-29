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
    label: "Deel AI SAT Score Threshold"
    group_label: "Parameters"
    type: number
    default_value: "3"
    description: "Filter to show only tickets with a Deel SAT score above this threshold."
  }

  parameter: agent_aisat_score_threshold {
    label: "Agent AI SAT Score Threshold"
    group_label: "Parameters"
    type: number
    default_value: "3"
    description: "Filter to show only tickets with a Agent SAT score above this threshold."
  }

#}

##################
#---SETS---#
##################

#{

  set: deel_aisat_analysis_fields {
    fields: [deel_ai_conversation_id, ticket_id, customer_sentiment_reasoning, agent_communication_reasoning, resolution_reasoning, operational_metrics_reasoning, final_sat_score, csat_agent_email, agent_csat_score, sat_score_vs_csat_difference]
  }

  set: agent_aisat_analysis_fields {
    fields: [deel_ai_conversation_id, ticket_id, agent_aisat_customer_sentiment_reasoning_duplicated, agent_aisat_agent_communication_reasoning_duplicated, agent_aisat_resolution_reasoning, agent_aisat_operational_metrics_reasoning, agent_aisat_final_score, csat_agent_email, agent_csat_score, agent_aisat_score_vs_csat_difference]
  }

#}


##################
#---DIMENSIONS---#
##################
#{

  dimension: has_agent_csat {
    label: "Deel AI SAT Has also Agent CSAT?"
    group_label: "3 - Deel AISAT"
    type: yesno
    sql: ${agent_csat_score} and ${final_sat_score} IS NOT NULL ;;
    description: "Indicates whether the ticket also has an Agent CSAT score & a Deel AISAT Score"
  }

  dimension: sat_csat_difference_bucket {
    label: "Deeel AI SAT vs CSAT Difference Bucket"
    group_label: "3 - Deel AISAT"
    type: string
    sql:
    CASE
      WHEN (${final_sat_score} - ${agent_csat_score}) <= -4 THEN '<= -4'
      WHEN (${final_sat_score} - ${agent_csat_score}) BETWEEN -4 AND -3 THEN '[-4, -3]'
      WHEN (${final_sat_score} - ${agent_csat_score}) BETWEEN -3 AND -2 THEN '[-3, -2]'
      WHEN (${final_sat_score} - ${agent_csat_score}) BETWEEN -2 AND -1 THEN '[-2, -1]'
      WHEN (${final_sat_score} - ${agent_csat_score}) BETWEEN -1 AND 0 THEN '[-1, 0]'
      WHEN (${final_sat_score} - ${agent_csat_score}) BETWEEN 0 AND 1 THEN '[0, 1]'
      WHEN (${final_sat_score} - ${agent_csat_score}) BETWEEN 1 AND 2 THEN '[1, 2]'
      WHEN (${final_sat_score} - ${agent_csat_score}) BETWEEN 2 AND 3 THEN '[2, 3]'
      WHEN (${final_sat_score} - ${agent_csat_score}) BETWEEN 3 AND 4 THEN '[3, 4]'
      ELSE '>= 4'
    END ;;
    description: "Buckets the difference between final Deel AI SAT score and Agent CSAT score into defined intervals from -4 to 4."
  }

  dimension: has_agent_csatand_agent_aisat {
    label: "Agent AI SAT Has also Agent CSAT?"
    group_label: "3 - Agent AISAT"
    type: yesno
    sql: ${agent_aisat_final_score} and ${final_sat_score} IS NOT NULL ;;
    description: "Indicates whether the ticket also has an Agent CSAT score & a Deel Agent Score"
  }

  dimension: agent_aisat_csat_difference_bucket {
    label: "Agent AI SAT vs CSAT Difference Bucket"
    group_label: "3 - Agent AISAT"
    type: string
    sql:
    CASE
      WHEN (${agent_aisat_final_score} - ${agent_csat_score}) <= -4 THEN '<= -4'
      WHEN (${agent_aisat_final_score} - ${agent_csat_score}) BETWEEN -4 AND -3 THEN '[-4, -3]'
      WHEN (${agent_aisat_final_score} - ${agent_csat_score}) BETWEEN -3 AND -2 THEN '[-3, -2]'
      WHEN (${agent_aisat_final_score} - ${agent_csat_score}) BETWEEN -2 AND -1 THEN '[-2, -1]'
      WHEN (${agent_aisat_final_score} - ${agent_csat_score}) BETWEEN -1 AND 0 THEN '[-1, 0]'
      WHEN (${agent_aisat_final_score} - ${agent_csat_score}) BETWEEN 0 AND 1 THEN '[0, 1]'
      WHEN (${agent_aisat_final_score} - ${agent_csat_score}) BETWEEN 1 AND 2 THEN '[1, 2]'
      WHEN (${agent_aisat_final_score} - ${agent_csat_score}) BETWEEN 2 AND 3 THEN '[2, 3]'
      WHEN (${agent_aisat_final_score} - ${agent_csat_score}) BETWEEN 3 AND 4 THEN '[3, 4]'
      ELSE '>= 4'
    END ;;
    description: "Buckets the difference between final Agent AI SAT score and Agent CSAT score into defined intervals from -4 to 4."
  }

#}

##################
#---MEASURES---#
##################


#{

  measure: avg_agent_csat_score {
    label: "End-User CSAT Score AVG"
    group_label: "5 - ZD End-User CSAT"
    type: average
    value_format: "0.00"
    sql: ${agent_csat_score} ;;
    description: "Average End-user CSAT score for agents."
    drill_fields: [deel_aisat_analysis_fields*]
  }


  ##Deel AISAT = E2E customer experience (strict, client-perspective, product-owned). to track Deel’s global support experience quality.

  measure: count_tickets_with_deel_aisat_score {
    label: "Deel AISAT Total Tickets #"
    group_label: "3 - Deel AISAT"
    type: count
    description: "Total number of tickets with a Deel AISAT Score."
    filters: [final_sat_score: "NOT NULL"]
    drill_fields: [deel_aisat_analysis_fields*]
  }

  measure: avg_final_sat_score {
    label: "Deel AISAT Score AVG"
    group_label: "3 - Deel AISAT"
    type: average
    sql: ${final_sat_score} ;;
    value_format: "0.00"
    description: "Average AI SAT score."
    drill_fields: [deel_aisat_analysis_fields*]
  }
  measure: low_sat_tickets {
    label: "Deel AISAT Score below threshold Count"
    group_label: "3 - Deel AISAT"
    type: number
    sql: COUNT(CASE WHEN ${final_sat_score} < {% parameter ai_sat_score_threshold %} THEN 1 END);;
    description: "Count of tickets where the AI SAT score is below the defined threshold in the parameter."
    drill_fields: [deel_aisat_analysis_fields*]
  }

  measure: low_sat_tickets_percentage {
    label: "Deel AISAT Score below threshold % "
    group_label: "3 - Deel AISAT"
    type: number
    sql: (COUNT(CASE WHEN ${final_sat_score} < {% parameter ai_sat_score_threshold %} THEN 1 END) / NULLIF(${count_tickets_with_deel_aisat_score}, 0));;
    value_format: "0.0%"
    description: "Percentage of tickets where the AI SAT score is below the threshold."
    drill_fields: [deel_aisat_analysis_fields*]
  }

  measure: avg_customer_sentiment_score {
    label: "Deel AISAT Sentiment Score AVG"
    group_label: "3 - Deel AISAT"
    type: average
    value_format: "0.00"
    sql: ${customer_sentiment_score} ;;
    description: "Average Customer Sentiment Score."
    drill_fields: [deel_aisat_analysis_fields*]
  }

  measure: avg_agent_communication_score {
    label: "Deel AISAT Communication Score AVG"
    group_label: "3 - Deel AISAT"
    type: average
    value_format: "0.00"
    sql: ${agent_communication_score} ;;
    description: "Average Agent Communication Score."
    drill_fields: [deel_aisat_analysis_fields*]
  }

  measure: avg_resolution_score {
    label: "Deel AISAT Resolution Score AVG"
    group_label: "3 - Deel AISAT"
    type: average
    value_format: "0.00"
    sql: ${resolution_score} ;;
    description: "Average Resolution Score."
    drill_fields: [deel_aisat_analysis_fields*]
  }

  measure: avg_operational_metrics_score {
    label: "Deel AISAT Operational Metrics Score AVG"
    group_label: "3 - Deel AISAT"
    type: average
    value_format: "0.00"
    sql: ${operational_metrics_score} ;;
    description: "Average Operational Metrics Score."
    drill_fields: [deel_aisat_analysis_fields*]
  }

  measure: sat_score_vs_csat_difference {
    label: "Deel AISAT vs End-User SAT delta"
    group_label: "6 - AI Vs End-User SAT Comparison"
    type: average
    value_format: "0.00"
    sql: ${final_sat_score} - ${agent_csat_score} ;;
    description: "Difference between Deel AISAT score and agent CSAT score."
    drill_fields: [deel_aisat_analysis_fields*]
  }


  ##Agent AISAT = agent performance fairness (agent-perspective, ops-owned). to evaluate/compare agents fairly.

  measure: count_tickets_with_agent_aisat_score {
    label: "Agent AISAT Total Tickets #"
    group_label: "4 - Agent AISAT"
    type: count
    description: "Total number of tickets with an Agent AISAT Score."
    filters: [agent_aisat_final_score: "NOT NULL"]
    drill_fields: [agent_aisat_analysis_fields*]
  }

  measure: avg_agent_aisat_final_score {
    label: "Agent AISAT Score AVG"
    group_label: "4 - Agent AISAT"
    type: average
    value_format: "0.00"
    sql: ${agent_aisat_final_score} ;;
    description: "Average final overall score assigned by the agent AISAT."
    drill_fields: [agent_aisat_analysis_fields*]
  }

  measure: low_agent_aisat_tickets {
    label: "Agent AISAT Score below threshold Count"
    group_label: "4 - Agent AISAT"
    type: number
    sql: COUNT(CASE WHEN ${agent_aisat_final_score} < {% parameter agent_aisat_score_threshold %} THEN 1 END);;
    description: "Count of tickets where the Agent AISAT score is below the defined threshold in the parameter."
    drill_fields: [agent_aisat_analysis_fields*]
  }

  measure: low_agent_aisat_tickets_percentage {
    label: "Agent AISAT Score below threshold %"
    group_label: "4 - Agent AISAT"
    type: number
    sql: (COUNT(CASE WHEN ${agent_aisat_final_score} < {% parameter agent_aisat_score_threshold %} THEN 1 END) / NULLIF(${count_tickets_with_agent_aisat_score}, 0));;
    value_format: "0.0%"
    description: "Percentage of tickets where the Agent AISAT score is below the threshold."
    drill_fields: [agent_aisat_analysis_fields*]
  }

  measure: avg_agent_aisat_customer_sentiment_score {
    label: "Agent AISAT Sentiment Score AVG"
    group_label: "4 - Agent AISAT"
    type: average
    value_format: "0.00"
    sql: ${agent_aisat_customer_sentiment_score_duplicated} ;;
    description: "Average Customer Sentiment Score.Is the same for Deel & Agent AISAT"
    drill_fields: [agent_aisat_analysis_fields*]
  }

  measure: avg_agent_aisat_agent_communication_score {
    label: "Agent AISAT Communication Score AVG"
    group_label: "4 - Agent AISAT"
    type: average
    value_format: "0.00"
    sql: ${agent_aisat_agent_communication_score_duplicated} ;;
    description: "Average Agent Communication Score. Is the same for Deel & Agent AISAT"
    drill_fields: [agent_aisat_analysis_fields*]
  }

  measure: avg_agent_aisat_resolution_score {
    label: "Agent AISAT Resolution Score AVG"
    group_label: "4 - Agent AISAT"
    type: average
    value_format: "0.00"
    sql: ${agent_aisat_resolution_score} ;;
    description: "Average resolution score assigned by the agent AISAT."
    drill_fields: [agent_aisat_analysis_fields*]
  }

  measure: avg_agent_aisat_operational_metrics_score {
    label: "Agent AISAT Operational Metrics Score AVG"
    group_label: "4 - Agent AISAT"
    type: average
    value_format: "0.00"
    sql: ${agent_aisat_operational_metrics_score} ;;
    description: "Average score assigned by the agent AISAT for operational metrics."
    drill_fields: [agent_aisat_analysis_fields*]
  }

  measure: agent_aisat_score_vs_csat_difference {
    label: "Agent AISAT vs End-User SAT delta"
    group_label: "6 - AI Vs End-User SAT Comparison"
    type: average
    value_format: "0.00"
    sql: ${agent_aisat_final_score} - ${agent_csat_score} ;;
    description: "Difference between Agent AISAT score and agent CSAT score."
    drill_fields: [agent_aisat_analysis_fields*]
  }


#}


}
