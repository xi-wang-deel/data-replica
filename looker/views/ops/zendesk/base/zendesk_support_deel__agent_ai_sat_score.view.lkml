view: zendesk_support_deel__agent_ai_sat_score {
  sql_table_name:
   -- if dev -- dev_analytics.zendesk.zendesk_support__agent_ai_sat_score
   -- if prod -- analytics.zendesk.zendesk_support__agent_ai_sat_score
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:02/27/25;;
## Updated date:02/27/25;;
## Description:'AI SAT scores for Zendesk support agents';;

#}

##################
#---DIMENSIONS---#
##################

#{

  ##Generic Details

  dimension: ticket_id {
    label: "ZD Ticket ID"
    group_label: "1 - Ticket Details"
    type: number
    primary_key: yes
    sql: ${TABLE}.ticket_id ;;
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico" height=16 width=16> {{ value }}</a> ;;
    description: "The unique identifier for the support ticket associated with the score."
  }

  dimension: deel_ai_conversation_id {
    label: "AI Conversation ID"
    group_label: "1 - Ticket Details"
    type: number
    sql: ${TABLE}.deel_ai_conversation_id ;;
    html: <a href="https://wiki.deel.network/a/ai-conversations/{{ value }}" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16>{{ value }}</a> ;;
    description: "The unique identifier for the AI conversation associated with the support ticket evaluation. It can be null if the user escalated without using Deel AI."
  }

  ##Deel AISAT = E2E customer experience (strict, client-perspective, product-owned). to track Deel’s global support experience quality.

  dimension: customer_sentiment_score {
    label: "Deel AISAT Customer Sentiment Score"
    group_label: "3 - Deel AISAT"
    type: number
    sql: ${TABLE}.customer_sentiment_score ;;
    description: "The customer sentiment score."
  }

  dimension: customer_sentiment_reasoning {
    label: "Deel AISAT Customer Sentiment Reasoning"
    group_label: "3 - Deel AISAT"
    type: string
    sql: ${TABLE}.customer_sentiment_reasoning ;;
    description: "A detailed explanation of the customer sentiment score."
  }

  dimension: agent_communication_score {
    label: "Deel AISAT Agent Communication Score"
    group_label: "3 - Deel AISAT"
    type: number
    sql: ${TABLE}.agent_communication_score ;;
    description: "AI Agent Communication Score."
  }

  dimension: agent_communication_reasoning {
    label: "Deel AISAT Agent Communication Reasoning"
    group_label: "3 - Deel AISAT"
    type: string
    sql: ${TABLE}.agent_communication_reasoning ;;
    description: "A brief explanation or rationale behind the agent communication score, providing insights into why the score was assigned."
  }

  dimension: resolution_score {
    label: "Deel AISAT Resolution Score"
    group_label: "3 - Deel AISAT"
    type: number
    sql: ${TABLE}.resolution_score ;;
    description: "AI resolution score."
  }

  dimension: resolution_reasoning {
    label: "Deel AISAT Resolution Reasoning"
    group_label: "3 - Deel AISAT"
    type: string
    sql: ${TABLE}.resolution_reasoning ;;
    description: "A detailed explanation of the resolution score."
  }

  dimension: operational_metrics_score {
    label: "Deel AISAT Operational Metrics Score"
    group_label: "3 - Deel AISAT"
    type: number
    sql: ${TABLE}.operational_metrics_score ;;
    description: "AI Operational Metric Score."
  }

  dimension: operational_metrics_reasoning {
    label: "Deel AISAT Operational Metrics Reasoning"
    group_label: "3 - Deel AISAT"
    type: string
    sql: ${TABLE}.operational_metrics_reasoning ;;
    description: "A detailed explanation of the operational metrics score, describing what factors contributed to the evaluation."
  }

  dimension: customer_sentiment_suggestions {
    label: "Deel AISAT Customer Sentiment Suggestions"
    group_label: "3 - Deel AISAT"
    type: string
    sql: ${TABLE}.customer_sentiment_suggestions ;;
    description: "Suggestions for improving customer sentiment during future interactions, based on the AI's sentiment analysis."
  }

  dimension: agent_communication_suggestions {
    label: "Deel AISAT Agent Communication Suggestions"
    group_label: "3 - Deel AISAT"
    type: string
    sql: ${TABLE}.agent_communication_suggestions ;;
    description: "Recommendations for improving agent communication, based on AI's analysis of the conversation."
  }

  dimension: resolution_suggestions {
    label: "Deel AISAT Resolution Suggestions"
    group_label: "3 - Deel AISAT"
    type: string
    sql: ${TABLE}.resolution_suggestions ;;
    description: "Suggestions for improving the resolution process."
  }

  dimension: operational_metrics_suggestions {
    label: "Deel AISAT Operational Metrics Suggestions"
    group_label: "3 - Deel AISAT"
    type: string
    sql: ${TABLE}.operational_metrics_suggestions ;;
    description: "Recommendations for improving operational metrics, focusing on efficiency improvements in the support process."
  }

  dimension: is_enduser_disconnected_reasoning {
    label: "Deel AISAT Is EndUser Disconnected Reasoning"
    group_label: "3 - Deel AISAT"
    type: string
    sql: ${TABLE}.is_enduser_disconnected_reasoning ;;
    description: "Indicates whether there is any evidence in the conversation that the end user disconnected or stopped responding prematurely. This reasoning is extracted from the conversation transcript and explains why the disconnection was or was not detected."
  }

  dimension: is_escalated_by_agent_reasoning {
    label: "Deel AISAT Is Escalated By Agent Reasoning"
    group_label: "3 - Deel AISAT"
    type: string
    sql: ${TABLE}.is_escalated_by_agent_reasoning ;;
    description: "Provides the reasoning behind whether the agent escalated the case. This includes references to the agent handing off the issue to a specialized or higher support team, which qualifies as an escalation."
  }

  dimension: is_enduser_disconnected {
    label: "Deel AISAT Is EndUser Disconnected?"
    group_label: "3 - Deel AISAT"
    type: yesno
    sql: ${TABLE}.is_enduser_disconnected;;
    description: "Boolean flag indicating whether the end user disconnected or stopped responding before the conversation ended. A value of `true` means the user disengaged prematurely; `false` means the conversation ended naturally."
  }

  dimension: is_escalated_by_agent {
    label: "Deel AISAT Is Escalated By Agent?"
    group_label: "3 - Deel AISAT"
    type: yesno
    sql: ${TABLE}.is_escalated_by_agent ;;
    description: "Boolean flag indicating whether the agent escalated the case to another team or support tier. A value of `true` means the agent handed the issue off to a specialized team; `false` means the agent handled the issue directly."
  }

  dimension: final_sat_score {
    label: "Deel AISAT AI SAT Score"
    group_label: "3 - Deel AISAT"
    type: number
    sql: ${TABLE}.final_sat_score ;;
    description: "The overall final AI-SAT score (1-5)."
  }


  ##Agent AISAT = agent performance fairness (agent-perspective, ops-owned). to evaluate/compare agents fairly.

  dimension: agent_aisat_customer_sentiment_score_duplicated {
    label: "Agent AISAT Customer Sentiment Score"
    group_label: "3 - Agent AISAT"
    type: number
    sql: ${TABLE}.customer_sentiment_score ;;
    description: "The customer sentiment score. Is the same for Deel & Agent AISAT"
  }

  dimension: agent_aisat_customer_sentiment_reasoning_duplicated {
    label: "Agent AISAT Customer Sentiment Reasoning"
    group_label: "3 - Agent AISAT"
    type: string
    sql: ${TABLE}.customer_sentiment_reasoning ;;
    description: "A detailed explanation of the customer sentiment score. Is the same for Deel & Agent AISAT"
  }

  dimension: agent_aisat_agent_communication_score_duplicated {
    label: "Agent AISAT Agent Communication Score"
    group_label: "3 - Agent AISAT"
    type: number
    sql: ${TABLE}.agent_communication_score ;;
    description: "AI Agent Communication Score. Is the same for both Deel & Agent AISAT"
  }

  dimension: agent_aisat_agent_communication_reasoning_duplicated {
    label: "Agent AISAT Agent Communication Reasoning"
    group_label: "3 - Agent AISAT"
    type: string
    sql: ${TABLE}.agent_communication_reasoning ;;
    description: "A brief explanation or rationale behind the agent communication score, providing insights into why the score was assigned. Is the same for Deel & Agent AISAT"
  }

  dimension: agent_aisat_resolution_score {
    label: "Agent AISAT Resolution Score"
    group_label: "4 - Agent AISAT"
    type: number
    sql: ${TABLE}.agent_aisat_resolution_score ;;
    description: "Score assigned by the agent AISAT for ticket resolution."
  }

  dimension: agent_aisat_resolution_reasoning {
    label: "Agent AISAT Resolution Reasoning"
    group_label: "4 - Agent AISAT"
    type: string
    sql: ${TABLE}.agent_aisat_resolution_reasoning ;;
    description: "Reasoning provided by the agent AISAT for ticket resolution."
  }

  dimension: agent_aisat_resolution_suggestions {
    label: "Agent AISAT Resolution Suggestions"
    group_label: "4 - Agent AISAT"
    type: string
    sql: ${TABLE}.agent_aisat_resolution_suggestions ;;
    description: "Suggestions provided by the agent AISAT for improving ticket resolution."
  }

  dimension: agent_aisat_operational_metrics_score {
    label: "Agent AISAT Operational Metrics Score"
    group_label: "4 - Agent AISAT"
    type: number
    sql: ${TABLE}.agent_aisat_operational_metrics_score ;;
    description: "Score assigned by the agent AISAT for operational metrics."
  }

  dimension: agent_aisat_operational_metrics_reasoning {
    label: "Agent AISAT Operational Metrics Reasoning"
    group_label: "4 - Agent AISAT"
    type: string
    sql: ${TABLE}.agent_aisat_operational_metrics_reasoning ;;
    description: "Reasoning behind the operational metrics scores provided by the agent AISAT."
  }

  dimension: agent_aisat_operational_metrics_suggestions {
    label: "Agent AISAT Operational Metrics Suggestions"
    group_label: "4 - Agent AISAT"
    type: string
    sql: ${TABLE}.agent_aisat_operational_metrics_suggestions ;;
    description: "Suggestions for improving operational metrics provided by the agent AISAT."
  }

  dimension: agent_aisat_is_enduser_disconnected_reasoning {
    label: "Agent AISAT Is EndUser Disconnected Reasoning"
    group_label: "3 - Agent AISAT"
    type: string
    sql: ${TABLE}.is_enduser_disconnected_reasoning ;;
    description: "Indicates whether there is any evidence in the conversation that the end user disconnected or stopped responding prematurely. This reasoning is extracted from the conversation transcript and explains why the disconnection was or was not detected. Is the same for both Deel & Agent AISAT"
  }

  dimension: agent_aisat_is_escalated_by_agent_reasoning {
    label: "Agent AISAT Is Escalated By Agent Reasoning"
    group_label: "3 - Agent AISAT"
    type: string
    sql: ${TABLE}.is_escalated_by_agent_reasoning ;;
    description: "Provides the reasoning behind whether the agent escalated the case. This includes references to the agent handing off the issue to a specialized or higher support team, which qualifies as an escalation. Is the same for both Deel & Agent AISAT"
  }

  dimension: agent_aisat_is_enduser_disconnected {
    label: "Agent AISAT Is EndUser Disconnected?"
    group_label: "3 - Agent AISAT"
    type: yesno
    sql: ${TABLE}.is_enduser_disconnected;;
    description: "Boolean flag indicating whether the end user disconnected or stopped responding before the conversation ended. A value of `true` means the user disengaged prematurely; `false` means the conversation ended naturally. Is the same for both Deel & Agent AISAT"
  }

  dimension: agent_aisat_is_escalated_by_agent {
    label: "Agent AISAT Is Escalated By Agent?"
    group_label: "3 - Agent AISAT"
    type: yesno
    sql: ${TABLE}.is_escalated_by_agent ;;
    description: "Boolean flag indicating whether the agent escalated the case to another team or support tier. A value of `true` means the agent handed the issue off to a specialized team; `false` means the agent handled the issue directly. Is the same for both Deel & Agent AISAT"
  }

  dimension: agent_aisat_final_score {
    label: "Agent AISAT Final Score"
    group_label: "4 - Agent AISAT"
    type: number
    sql: ${TABLE}.agent_aisat_final_score ;;
    description: "Final overall score assigned by the agent AISAT."
  }


  ####CSAT
  dimension: csat_owner_agent_id {
    hidden: yes
    label: "Agent ID"
    group_label: "5 - ZD End-User CSAT"
    type: string
    sql: ${TABLE}.csat_owner_agent_id ;;
    description: "Agent ID receiving the CSAT."
  }

  dimension: csat_agent_email {
    label: "Agent Email"
    group_label: "5 - ZD End-User CSAT"
    type: string
    sql: ${TABLE}.csat_agent_email ;;
    description: "Email address of the agent assessed by the CSAT."
  }

  dimension: agent_csat_score {
    label: "Agent CSAT Score"
    group_label: "5 - ZD End-User CSAT"
    type: number
    sql: ${TABLE}.agent_csat_score ;;
    description: "Score of the CSAT from 1 to 5."
  }

  ###Agent Attribution

  dimension: agent_with_csat_email {
    label: "Agent - CSAT Owner"
    group_label: "2- Agent Attribution"
    type: string
    sql: ${TABLE}.csat_agent_email ;;
    description: "Email address of the agent who received the CSAT."
  }

  dimension: top_agent_by_assigned_time_email {
    label: "Agent - Most Assigned"
    group_label: "2- Agent Attribution"
    type: string
    sql: ${TABLE}.top_agent_by_assigned_time_email ;;
    description: "Email address of the agent who spent the most time assigned to the ticket."
  }

  dimension: top_agent_by_open_time_email {
    label: "Agent - Most Active"
    group_label: "2- Agent Attribution"
    type: string
    sql: ${TABLE}.top_agent_by_open_time_email ;;
    description: "Email address of the agent who spent the most time in open status on the ticket."
  }

  ####Timestamps

  dimension_group: ticket_updated_at {
    label: "ZD Ticket Updated"
    group_label: "0 - Timestamps"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.ticket_updated_at ;;
    description: "The timestamp of the most recent update made to the ticket."
  }

  dimension_group: sat_score_created_at {
    label: "SAT Score Created"
    group_label: "0 - Timestamps"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.sat_score_created_at ;;
    description: "The timestamp when the analysis was created."
  }

#}
}
