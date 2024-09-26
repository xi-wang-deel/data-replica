view: slack_deel__onboarding_fast_lane_requests {
  sql_table_name:
    -- if dev -- @{dev_DATABASE}.@{slack_SCHEMA}.slack_deel__onboarding_fast_lane_requests
    -- if prod -- @{prod_DATABASE}.@{slack_SCHEMA}.slack_deel__onboarding_fast_lane_requests
    ;;
##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:09/28/23;;
## Updated date:09/28/23;;
## Description:'Data Owner: Javier Gamboa, Ops Data\n\nSlack Channel ID: C03EHCA0GM6\n\nOPS Owner: Jaafar Al Tell (jaafar.altell@deel.com)\n\nDev Owner: Piotr Goral (piotr.goral@deel.com)\n\nTable with all messages sent to Onboarding fast lane slack channel, daily used by operations to manage tasks that require fast action.\n';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [channel_message_id, requester_email, onboarding_manager_email, customer_name, corresponding_business_unit, type, created_at_date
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
    type: string
    sql: ${TABLE}.channel_message_id ;;
    html: <a href="https://letsdeel.slack.com/archives/C03EHCA0GM6/p{{ value }}" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Primary Key - hyperlink to slack message"
  }

  dimension: requester_email {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.requester_email ;;
    description: "Requester Deel Email"
  }

  dimension: onboarding_manager_email {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.onboarding_manager_email ;;
    description: "Onboarding Manager Deel email"
  }

  dimension: customer_name {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.customer_name ;;
    description: "Customer name defined in message"
  }

  dimension: corresponding_business_unit {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.corresponding_business_unit ;;
    description: "Product Business Unit"
  }

  dimension: type {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.type ;;
    description: "Issue type"
  }

  dimension: what_problem_are_you_experiencing {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.what_problem_are_you_experiencing ;;
    description: "Issue description"
  }

  dimension: link {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.link ;;
    description: "Link defined to the message"
  }

  dimension: emoji_reactions {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.emoji_reactions ;;
    description: "Emojis applied to the message"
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

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    label: "Count"
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
