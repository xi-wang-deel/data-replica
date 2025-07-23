view: fact_intryc_disputes {
  sql_table_name:
   -- if dev -- dev_analytics.ops.fact_intryc_disputes
   -- if prod -- analytics.ops.fact_intryc_disputes
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:07/22/25;;
## Updated date:07/22/25;;
## Description:' Table with Intryc Disputes. ';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: pk {
    label: "PK"
    group_label: "1 - Dispute Details"
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.pk ;;
    description: "Primary Key"
  }

  dimension: dispute_id {
    label: "Dispute ID"
    group_label: "1 - Dispute Details"
    type: string
    sql: ${TABLE}.dispute_id ;;
    description: "Unique identifier of the dispute case linked to the agent's evaluation."
  }

  dimension: intryc_ticket_id {
    label: "Intryc ID"
    group_label: "1 - Dispute Details"
    hidden: yes
    type: string
    sql: ${TABLE}.intryc_ticket_id ;;
    html: <a href="https://deel.intryc.com/tickets/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.getsentify.ai" height=16 width=16> {{ value }}</a> ;;
    description: "Unique identifier for the ticket within the Intryc system. This ID links the evaluation to the specific ticket that was handled by the agent and reviewed by the team lead."
  }

  dimension: evaluation_id {
    label: "Evaluation ID"
    group_label: "1 - Dispute Details"
    hidden: yes
    type: string
    sql: ${TABLE}.evaluation_id ;;
    description: "Unique identifier for each evaluation record. This ID is used to link the evaluation with other related data points and ensures that each evaluation is uniquely tracked."
  }

  dimension: zendesk_ticket_id {
    label: "Zendesk ID"
    group_label: "1 - Dispute Details"
    hidden: yes
    type: string
    sql: ${TABLE}.zendesk_ticket_id ;;
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico" height=16 width=16> {{ value }}</a> ;;
    description: "Identifier for the ticket within Zendesk, if applicable. This field links the evaluation to the specific Zendesk ticket that was reviewed."
  }

  dimension: dispute_score_id {
    label: "Dispute Score ID"
    group_label: "1 - Dispute Details"
    type: string
    sql: ${TABLE}.dispute_score_id ;;
    description: "Unique identifier for each dispute score raised by an agent regarding their evaluation."
  }

  dimension: dispute_status {
    label: "Dispute Status"
    group_label: "1 - Dispute Details"
    type: string
    sql: ${TABLE}.dispute_status ;;
    description: "Current status of the dispute (e.g., open, resolved, pending)."
  }

  dimension: dispute_outcome {
    label: "Dispute Outcome"
    group_label: "1 - Dispute Details"
    type: string
    sql: ${TABLE}.dispute_outcome ;;
    description: "Final outcome of the dispute (e.g., accepted, rejected)."
  }

  dimension: disputant_name {
    label: "Disputant Name"
    group_label: "3 - Disputant Details"
    type: string
    sql: ${TABLE}.disputant_name ;;
    description: "Full name of the person who submitted the dispute."
  }

  dimension: disputant_email {
    label: "Disputant Email"
    group_label: "3 - Disputant Details"
    type: string
    sql: ${TABLE}.disputant_email ;;
    description: "Email address of the person who submitted the dispute."
  }

  dimension: evaluator_name {
    label: "Evaluator Name"
    group_label: "4 - Evaluator Details"
    type: string
    sql: ${TABLE}.evaluator_name ;;
    description: "Name of the evaluator who conducted the review. This field is used to personalize and identify the evaluator."
  }

  dimension: evaluator_email {
    label: "Evaluator Email"
    group_label: "4 - Evaluator Details"
    type: string
    sql: ${TABLE}.evaluator_email ;;
    description: "Email address of the evaluator who conducted the review. This field is used to identify who performed the evaluation."
  }

  dimension: resolved_by_name {
    label: "Resolver Name"
    group_label: "5 - Resolver Details"
    type: string
    sql: ${TABLE}.resolved_by_name ;;
    description: "Name of the person who resolved the dispute."
  }

  dimension: resolved_by_email {
    label: "Resolver Email"
    group_label: "5 - Resolver Details"
    type: string
    sql: ${TABLE}.resolved_by_email ;;
    description: "Email address of the person who resolved the dispute."
  }

  dimension: criterion_name {
    label: "Disputed Criterion Name"
    group_label: "1 - Dispute Details"
    type: string
    sql: ${TABLE}.criterion_name ;;
    description: "Name of the criterion being evaluated and disputed."
  }

  dimension: dispute_comments {
    label: "Dispute Comments"
    group_label: "1 - Dispute Details"
    type: string
    sql: ${TABLE}.dispute_comments ;;
    description: "Comments provided by the disputing agent explaining the reason for the dispute."
  }

  dimension: disputant_comment {
    label: "Disputant Comment"
    group_label: "1 - Dispute Details"
    type: string
    sql: ${TABLE}.disputant_comment ;;
    description: "Comments from the disputant."
  }

  dimension: resolution_comment {
    label: "Resolution Comment"
    group_label: "1 - Dispute Details"
    type: string
    sql: ${TABLE}.resolution_comment ;;
    description: "Comments from the evaluator or reviewer resolving the dispute."
  }

  dimension: disputed_rating_score {
    label: "Disputed Rating Score"
    group_label: "1 - Dispute Details"
    type: string
    sql: ${TABLE}.disputed_rating_score ;;
    description: "Original rating score that the agent is disputing."
  }

  dimension: proposed_rating_score {
    label: "Proposed Rating Score"
    group_label: "1 - Dispute Details"
    type: string
    sql: ${TABLE}.proposed_rating_score ;;
    description: "New or suggested rating score proposed during the dispute resolution."
  }

  dimension: is_accepted {
    label: "Is Dispute Accepted?"
    group_label: "1 - Dispute Details"
    type: yesno
    sql: ${TABLE}.is_accepted ;;
    description: "Boolean flag indicating if the dispute was accepted."
  }

  dimension_group: created_at {
    label: "Created"
    group_label: "2 - Created At Timeframes"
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
    sql: ${TABLE}.created_at ;;
    description: "Timestamp when the dispute was initially created."
  }

  dimension_group: updated_at {
    label: "Updated"
    group_label: "2 - Updated At Timeframes"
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
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp when the dispute was last updated."
  }

  dimension_group: submitted_at {
    label: "Submitted"
    group_label: "2 - Submitted At Timeframes"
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
    sql: ${TABLE}.submitted_at ;;
    description: "Timestamp when the dispute was officially submitted by the agent."
  }

#}

}
