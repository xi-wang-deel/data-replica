
view: slack_deel__support_to_success_requests {
  sql_table_name:
   -- if dev -- dev_analytics.ops.slack_deel__support_to_success_requests
   -- if prod -- analytics.ops.slack_deel__support_to_success_requests
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:01/28/25;;
## Updated date:01/28/25;;
## Description:'Slack channel #support-to-success metrics';;

#}


##################
#------SETS------#
##################

#{

  set: detail {
    fields: [channel_message_id, requester, request_type, client_profile_link, client_organization_link, employee_ic_profile_link, created_at_date
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: channel_message_id {
    label: "Message Link"
    group_label: "1 - Requests Details"
    primary_key: yes
    type: string
    sql: ${TABLE}.channel_message_id ;;
    html: <a href="https://letsdeel.slack.com/archives/C07S1CH0EE8/p{{ value }}" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Primary Key"
  }

  dimension: requester {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.requester ;;
    description: "Requester Deel username or handle."
  }

  dimension: request_type {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.request_type ;;
    description: "The type of request submitted (e.g., Pending Response, SLA breach)."
  }

  dimension: client_profile_link {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.client_profile_link ;;
    description: "A link to the client's profile on Deel."
  }

  dimension: client_organization_link {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.client_organization_link ;;
    description: "A link to the client's organization overview on Deel."
  }

  dimension: employee_ic_profile_link {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.employee_ic_profile_link ;;
    description: "A link to the employee's or independent contractor's profile on Deel, if available."
  }

  dimension: zendesk_link {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.zendesk_link ;;
    description: "A link to the related Zendesk ticket for the request."
  }

  dimension: customer_success_owner_manager {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.customer_success_owner_manager ;;
    description: "The Customer Success Manager or Owner responsible for the request."
  }

  dimension: account_owner {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.account_owner ;;
    description: "The Account Owner associated with the client."
  }

  dimension: details_of_pending_info_or_issue {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.details_of_pending_info_or_issue ;;
    description: "Details about the pending information or issue related to the request."
  }

  dimension: requested_next_steps {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.requested_next_steps ;;
    description: "The next steps requested to resolve the issue or clarify the request."
  }

  dimension: username {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.username ;;
    description: "The username of the individual submitting the request."
  }

  dimension: emoji_reactions {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.emoji_reactions ;;
    description: "The first emoji reaction associated with the request (if any)."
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
    description: "Timestamp for message creation"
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
    description: "Timestamp for message update"
  }

##################
#----MEASURES----#
##################

#{

  measure: count {
    label: "Count"
    type: count
    drill_fields: [detail*]
  }

#}

#}

}
