 view: satisfaction_rating {
  sql_table_name:
   -- if dev -- dev_analytics.zendesk.zendesk_support_deel__satisfaction_rating
   -- if prod -- analytics.zendesk.zendesk_support_deel__satisfaction_rating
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

  dimension: csat_agent_name {
    group_label: "CSAT Agent"
    type: string
    sql: ${TABLE}.csat_agent_name ;;
    description: "Agent that recevied the csat score"
  }

  dimension: csat_agent_email {
    group_label: "CSAT Agent"
    type: string
    sql: ${TABLE}.csat_agent_email ;;
    description: "The email of the CSAT agent."
  }

  dimension: csat_agent_team_lead {
    group_label: "CSAT Agent"
    type: string
    sql: ${TABLE}.csat_agent_team_lead ;;
    description: "Team the agent belongs to in ZD"
  }

  dimension: csat_agent_pod {
    group_label: "CSAT Agent"
    type: string
    sql: ${TABLE}.csat_agent_pod ;;
    description: "Pod the agent belongs to in ZD"
  }

  dimension: csat_agent_department {
    group_label: "CSAT Agent"
    type: string
    sql: ${TABLE}.csat_agent_department ;;
    description: "Agent Org Chart Department"
  }

  dimension: csat_agent_direct_manager_email {
    group_label: "CSAT Agent"
    type: string
    sql: ${TABLE}.csat_agent_direct_manager_email ;;
    description: "Agent Org Chart Direct Manager Email"
  }

  dimension: csat_agent_direct_manager_name {
    group_label: "CSAT Agent"
    type: string
    sql: ${TABLE}.csat_agent_direct_manager_name ;;
    description: "Agent Org Chart Direct Manager Name"
  }

  dimension: csat_reason {
    group_label: "CSAT details"
    type: string
    sql: ${TABLE}.csat_reason ;;
    description: "Customer field for feedback towards the reason for the score submitted"
  }

  # dimension: csat_group_assigned_name {
  #   group_label: "CSAT Group"
  #   type: string
  #   sql: ${TABLE}.csat_group_assigned_name ;;
  #   description: "Group that was assigned at the time of the CSAT score"
  # }

  dimension: csat_group_assigned_category {
    group_label: "CSAT Group"
    type: string
    sql: ${TABLE}.csat_group_assigned_category ;;
    description: "Group category that was assigned at the time of the CSAT score"
  }

  dimension: csat_agent_resolution {
    group_label: "CSAT"
    type: string
    sql: ${TABLE}.csat_agent_resolution ;;
    description: "Customer field for feedback towards the agents resolution"
  }

  dimension: csat_other_feedback {
    group_label: "CSAT details"
    type: string
    sql: ${TABLE}.csat_other_feedback ;;
    description: "Customer other freetext feedback they can submit"
  }

  dimension: csat_agent_csat_followup {
    group_label: "CSAT"
    type: string
    sql: ${TABLE}.csat_agent_csat_followup ;;
    description: "Customer freetext feedback"
  }

  dimension: csat_answer1 {
    group_label: "CSAT Answers"
    type: string
    sql: ${TABLE}.csat_answer1 ;;
    description: "Enduser First Question Answer"
  }

  dimension: csat_answer2 {
    group_label: "CSAT Answers"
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

  dimension: csat_follow_up_answer {
    group_label: "CSAT Answers"
    type: string
    sql: ${TABLE}.csat_follow_up_answer ;;
    description: "Customers' follow-up answer given."
  }

  dimension: csat_agent_age {
    group_label: "CSAT Agent"
    type: number
    sql: ${TABLE}.csat_agent_age ;;
    description: "Months the agent has been already working in the company"
  }

  dimension: csat_score {
    group_label: "CSAT Score"
    type: number
    sql: ${TABLE}.csat_score ;;
    description: "Customers' csat score (1 to 5)"
  }

  dimension: csat_agent_cohort_flag {
    group_label: "CSAT Agent"
    type: yesno
    sql: ${TABLE}.csat_agent_cohort_flag ;;
    description: "Boolean to have the possibility to filter out the casts the new agents received in their training period - Usually is 3 weeks after their starting date"
  }

 #dimension: is_negative_csat {
 #  type: string
 #  sql: ${TABLE}.is_negative_csat ;;
 #  description: "Field in the Zendesk Ticket that indicates if the csat is still negative or was reverted afterwards"
 #}

  dimension: is_dsat_remediated_in_followup {
    group_label: "DSAT flags"
    label: "Is DSAT Remediated in Follow up?"
    type: yesno
    sql: ${TABLE}.is_dsat_remediated_in_followup ;;
    description: "Flag to indicate tickets where the DSAT was remediated in a following interaction and the enduser gave a new score of 4 or 5"
  }

  dimension: is_successfull_dsat_followup_remediation {
    group_label: "DSAT flags"
    label: "Is a Successful DSAT Follow up Remediation?"
    type: yesno
    sql: ${TABLE}.is_successfull_dsat_followup_remediation ;;
    description: "Flag to indicate tickets that are a  remediation for a previous DSAT and now the enduser gave a new score of 4 or 5"
  }

  dimension: dsat_remediation_ticket_id {
    group_label: "DSAT"
    type: number
    sql: ${TABLE}.dsat_remediation_ticket_id ;;
    html: <img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }} ;;
    link: {
      label: "DSAT Remediation Ticket ID"
      url: "https://letsdeel.zendesk.com/agent/tickets/{{ value }}"
      icon_url: "https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico"
    }
    description: "Unique ID of the latest linked ticket created to remediate the DSAT"
  }

  dimension: intryc_evaluator_name {
    group_label: "Intryc Evaluations"
    label: "Evaluator Name"
    type: string
    sql: ${TABLE}.intryc_evaluator_name ;;
    description: "Name of the evaluator who conducted the review. This field is used to personalize and identify the evaluator."
  }

  dimension: intryc_evaluator_email {
    group_label: "Intryc Evaluations"
    label: "Evaluator Email"
    type: string
    sql: ${TABLE}.intryc_evaluator_email ;;
    description: "Email address of the evaluator who conducted the review. This field is used to identify who performed the evaluation."
  }

  dimension: intryc_reviewee_name {
    group_label: "Intryc Evaluations"
    label: "Reviewee Name"
    type: string
    sql: ${TABLE}.intryc_reviewee_name ;;
    description: "Name of the agent who was reviewed. This field personalizes the evaluation and helps in identifying the individual evaluated."
  }

  dimension: intryc_reviewee_email {
    group_label: "Intryc Evaluations"
    label: "Reviewee Email"
    type: string
    sql: ${TABLE}.intryc_reviewee_email ;;
    description: "Email address of the agent who was reviewed. This field is used to identify which agent's performance was evaluated."
  }

  dimension: intryc_evaluation_score {
    group_label: "Intryc Evaluations"
    label: "Score"
    type: number
    sql: ${TABLE}.intryc_evaluation_score ;;
    value_format: "0.0%"
    description: "Numerical score given by the evaluator based on the agent's performance. This score is typically based on predefined criteria and categories."
  }

  dimension: intryc_list_qa_flywheel_question_comments {
    group_label: "Intryc Evaluations"
    label: "List of QA and Flywheel Question Comments"
    type: string
    sql: ${TABLE}.intryc_list_qa_flywheel_question_comments ;;
    html: "<div style='white-space: pre-wrap; word-wrap: break-word; text-align: left;'>{{ value }}</div>" ;;
    description: "List of QA Data Capture and Flywheel (question groups) question comments formated and groupped togather."
  }

  dimension: intryc__list_of_all_question_comments {
    group_label: "Intryc Evaluations"
    label: "List of All Question Comments"
    type: string
    sql: ${TABLE}.intryc__list_of_all_question_comments ;;
    html: "<div style='white-space: pre-wrap; word-wrap: break-word; text-align: left;'>{{ value }}</div>" ;;
    description: "List of all question comments formated and groupped togather, regarless of the question group."
  }

  dimension_group: csat_agent_cohort {
    group_label: "CSAT Agent"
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
    sql: ${TABLE}.csat_agent_cohort ;;
    description: "Timestamp indicating the cohort the agent belongs to - usually the day the started working in the company"
  }

  dimension_group: csat_agent_cohort_starting_flag {
    group_label: "CSAT Agent"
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
    sql: ${TABLE}.csat_agent_cohort_starting_flag ;;
    description: "Timestamp indicating the moment the agent finished the training period and their tickets csats will be considered to track their performance"
  }

  dimension_group: csat_inserted_at {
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
    sql: ${TABLE}.csat_inserted_at ;;
    description: "Csat Insertion Timestamp"
  }

  dimension_group: dsat_remediation_created_at {
    type: time
    group_label: "DSAT"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.dsat_remediation_created_at ;;
    description: "Timestamp of when the latest linked ticket to remediate the DSAT was created"
  }

  dimension_group: intryc_completed_at {
    type: time
    group_label: "Intryc Evaluations"
    label: "Evaluation Completed At"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.intryc_evaluation_date ;;
    description: "Timestamp indicating when the evaluation was completed. This field helps in tracking the completion time of the evaluation process."
  }
#}

##################
#----MEASURES----#
##################

#{


#}
}
