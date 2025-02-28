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

  dimension: customer_sentiment_score {
    label: "Customer Sentiment Score"
    group_label: "2 - AI Analysis"
    type: number
    sql: ${TABLE}.customer_sentiment_score ;;
    description: "The customer sentiment score."
  }

  dimension: customer_sentiment_reasoning {
    label: "Customer Sentiment Reasoning"
    group_label: "2 - AI Analysis"
    type: string
    sql: ${TABLE}.customer_sentiment_reasoning ;;
    description: "A detailed explanation of the customer sentiment score."
  }

  dimension: agent_communication_score {
    label: "Agent Communication Score"
    group_label: "2 - AI Analysis"
    type: number
    sql: ${TABLE}.agent_communication_score ;;
    description: "AI Agent Communication Score"
  }

  dimension: agent_communication_reasoning {
    label: "Agent Communication Reasoning"
    group_label: "2 - AI Analysis"
    type: string
    sql: ${TABLE}.agent_communication_reasoning ;;
    description: "A brief explanation or rationale behind the agent communication score, providing insights into why the score was assigned."
  }

  dimension: resolution_score {
    label: "Resolution Score"
    group_label: "2 - AI Analysis"
    type: number
    sql: ${TABLE}.resolution_score ;;
    description: "AI resolution score."
  }

  dimension: resolution_reasoning {
    label: "Resolution Reasoning"
    group_label: "2 - AI Analysis"
    type: string
    sql: ${TABLE}.resolution_reasoning ;;
    description: "A detailed explanation of the resolution score."
  }

  dimension: operational_metrics_score {
    label: "Operational Metrics Score"
    group_label: "2 - AI Analysis"
    type: number
    sql: ${TABLE}.operational_metrics_score ;;
    description: "AI Operantional Metric Score"
  }

  dimension: operational_metrics_reasoning {
    label: "Operational Metrics Reasoning"
    group_label: "2 - AI Analysis"
    type: string
    sql: ${TABLE}.operational_metrics_reasoning ;;
    description: "A detailed explanation of the operational metrics score, describing what factors contributed to the evaluation."
  }

  dimension: final_sat_score {
    label: "AI SAT Score"
    group_label: "2 - AI Analysis"
    type: number
    sql: ${TABLE}.final_sat_score ;;
    description: "The overall final AI-SAT score (1-5)."
  }

  dimension: csat_owner_agent_id {
    hidden: yes
    label: "Agent ID"
    group_label: "3 - ZD End-User CSAT"
    type: string
    sql: ${TABLE}.csat_owner_agent_id ;;
    description: "Agent ID receiving the CSAT."
  }

  dimension: csat_agent_email {
    label: "Agent Email"
    group_label: "3 - ZD End-User CSAT"
    type: string
    sql: ${TABLE}.csat_agent_email ;;
    description: "Email address of the agent assessed by the CSAT."
  }

  dimension: agent_csat_score {
    label: "Agent CSAT Score"
    group_label: "3 - ZD End-User CSAT"
    type: number
    sql: ${TABLE}.agent_csat_score ;;
    description: "Score of the CSAT from 1 to 5."
  }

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
