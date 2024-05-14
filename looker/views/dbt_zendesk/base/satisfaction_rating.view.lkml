 view: satisfaction_rating {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_zendesk_support.zendesk_support_deel__satisfaction_rating
   -- if prod -- analytics.dbt_zendesk_support.zendesk_support_deel__satisfaction_rating
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:04/05/24;;
## Updated date:04/05/24;;
## Description:" This table stores all customer satisfaction feedback. The feedback comes from different sources, such as Zendesk or chatbot providers Cohere & Zowie. The table combines all these sources and assigns one satisfaction score (CSAT) per ticket ID. Additionally, the table tracks if customer satisfaction was offered to the customer, even if they haven't replied. This model assumes that each ticket can have only one L1 and only one L2 score and that the table keeps track of the last satisfaction score inserted for each ticket. If in the future you want to extend the model to allow multiple satisfaction scores per ticket, you would need to modify the table structure accordingly. ";;

#}

##################
#------SETS------#
##################

#{


#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: ticket_id {
    type: number
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.ticket_id ;;
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }}</a> ;;
    description: "Primary key. Automatically assigned when the ticket is created."
  }

  dimension: csat_source {
    label: "CSAT Source"
    type: string
    sql: ${TABLE}.csat_source ;;
    description: "Indicates the source that captured the CSAT: Zendesk, Simplesat, Cohere or Zowie."
  }

  dimension: l1_csat_agent_name {
    group_label: "L1 CSAT"
    type: string
    sql: ${TABLE}.l1_csat_agent_name ;;
    description: "Agent that recevied the L1 csat score"
  }

  dimension: l1_csat_agent_email {
    group_label: "L1 CSAT"
    type: string
    sql: ${TABLE}.l1_csat_agent_email ;;
    description: "The email of the Level 2 CSAT agent."
  }

  dimension: l1_csat_agent_team_lead {
    group_label: "L1 CSAT"
    type: string
    sql: ${TABLE}.l1_csat_agent_team_lead ;;
    description: "Team the agent belongs to"
  }

  dimension: l1_csat_agent_pod {
    group_label: "L1 CSAT"
    type: string
    sql: ${TABLE}.l1_csat_agent_pod ;;
    description: "Pod the agent belongs to"
  }

  dimension: l1_csat_reason {
    group_label: "L1 CSAT"
    type: string
    sql: ${TABLE}.l1_csat_reason ;;
    description: "Customer field for feedback towards the reason for the score submitted"
  }

  dimension: l1_csat_agent_resolution {
    group_label: "L1 CSAT"
    type: string
    sql: ${TABLE}.l1_csat_agent_resolution ;;
    description: "Customer field for feedback towards the agents resolution"
  }

  dimension: l1_csat_other_feedback {
    group_label: "L1 CSAT"
    type: string
    sql: ${TABLE}.l1_csat_other_feedback ;;
    description: "Customer other freetext feedback they can submit"
  }

  dimension: l1_csat_agent_csat_followup {
    group_label: "L1 CSAT"
    type: string
    sql: ${TABLE}.l1_csat_agent_csat_followup ;;
    description: "Customer freetext feedback"
  }

  dimension: csat_answer1 {
    group_label: "CSAT"
    type: string
    sql: ${TABLE}.csat_answer1 ;;
    description: "Enduser First Question Answer"
  }

  dimension: csat_answer2 {
    group_label: "CSAT"
    type: string
    sql: ${TABLE}.csat_answer2 ;;
    description: "Enduser Second Question Answer"
  }

  dimension: csat_additional_feedback {
    group_label: "CSAT"
    type: string
    sql: ${TABLE}.csat_additional_feedback ;;
    description: "Enduser Freetext Additional Feeddbackr"
  }

  dimension: l2_csat_follow_up_answer {
    group_label: "L2 CSAT"
    type: string
    sql: ${TABLE}.l2_csat_follow_up_answer ;;
    description: "Customers' follow-up answer given by the L2 score."
  }

  dimension: l2_csat_agent_name {
    group_label: "L2 CSAT"
    type: string
    sql: ${TABLE}.l2_csat_agent_name ;;
    description: "The name of the Level 2 CSAT agent."
  }

  dimension: l2_csat_agent_email {
    group_label: "L2 CSAT"
    type: string
    sql: ${TABLE}.l2_csat_agent_email ;;
    description: "The email of the Level 2 CSAT agent."
  }

  dimension: l1_csat_agent_age {
    group_label: "L1 CSAT"
    type: number
    sql: ${TABLE}.l1_csat_agent_age ;;
    description: "Months the agent has been already working in the company"
  }

  dimension: l1_csat_score {
    group_label: "L1 CSAT"
    type: number
    sql: ${TABLE}.l1_csat_score ;;
    description: "Customers' L1 csat score (1 to 5)"
  }

  dimension: l2_csat_score {
    group_label: "L2 CSAT"
    type: number
    sql: ${TABLE}.l2_csat_score ;;
    description: "Customers' L2 CSAT score (1 to 5)"
  }

  dimension: l1_csat_agent_cohort_flag {
    group_label: "L1 CSAT"
    type: yesno
    sql: ${TABLE}.l1_csat_agent_cohort_flag ;;
    description: "Boolean to have the possibility to filter out the casts the new agents received in their training period - Usually is 3 weeks after their starting date"
  }

 #dimension: is_negative_csat {
 #  type: string
 #  sql: ${TABLE}.is_negative_csat ;;
 #  description: "Field in the Zendesk Ticket that indicates if the csat is still negative or was reverted afterwards"
 #}

  dimension: is_dsat_remediated_in_followup {
    group_label: "L1 CSAT"
    label: "Is DSAT Remediated in Follow up?"
    type: yesno
    sql: ${TABLE}.is_dsat_remediated_in_followup ;;
    description: "Flag to indicate tickets where the DSAT was remediated in a following interaction and the enduser gave a new score of 4 or 5"
  }

  dimension: is_successfull_dsat_followup_remediation {
    group_label: "L1 CSAT"
    label: "Is a Successful DSAT Follow up Remediation?"
    type: yesno
    sql: ${TABLE}.is_successfull_dsat_followup_remediation ;;
    description: "Flag to indicate tickets that are a  remediation for a previous DSAT and now the enduser gave a new score of 4 or 5"
  }

  dimension_group: l1_csat_agent_cohort {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.l1_csat_agent_cohort ;;
    description: "Timestamp indicating the cohort the agent belongs to - usually the day the started working in the company"
  }

  dimension_group: l1_csat_agent_cohort_starting_flag {
    group_label: "L1 CSAT"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.l1_csat_agent_cohort_starting_flag ;;
    description: "Timestamp indicating the moment the agent finished the training period and their tickets csats will be considered to track their performance"
  }

  dimension_group: l1_csat_inserted_at {
    group_label: "L1 CSAT"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.l1_csat_inserted_at ;;
    description: "L1 Csat Insertion Timestamp"
  }

  dimension_group: l2_csat_inserted_at {
    group_label: "L2 CSAT"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.l2_csat_inserted_at ;;
    description: "L2 Csat Insertion Timestamp"
  }

#}

##################
#----MEASURES----#
##################

#{


#}

}
