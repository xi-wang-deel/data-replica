view: slack_deel__gtm_fast_lane_requests {
  sql_table_name:
    -- if dev -- @{dev_DATABASE}.@{slack_SCHEMA}.slack_deel__gtm_fast_lane_requests
    -- if prod -- @{prod_DATABASE}.@{slack_SCHEMA}.slack_deel__gtm_fast_lane_requests
    ;;
##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:09/28/23;;
## Updated date:09/28/23;;
## Description:'Data Owner: Javier Gamboa, Ops Data\n\nSlack Channel ID: C048CGP569Y\n\nOPS Owner: Jaafar Al Tell (jaafar.altell@deel.com)\n\nDev Owner: Piotr Goral (piotr.goral@deel.com)\n\nTable with all messages sent to GTM fast lane slack channel, daily used by operations to manage tasks that require fast action.\n';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [channel_message_id, created_at_time, requester_email, department, opportunity_stage, corresponding_business_unit, customer_name, customer_type, customer_country, question_topic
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
    html: <a href="https://letsdeel.slack.com/archives/C048CGP569Y/p{{ value }}" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Primary Key - hyperlink to slack message"
  }

  dimension: requester_email {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.requester_email ;;
    description: "Requester identifier email"
  }

  dimension: department {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.department ;;
    description: "Requester Department"
  }

  dimension: opportunity_stage {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.opportunity_stage ;;
    description: "Salesforce defined opportunity stage"
  }

  dimension: slack_channel {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.slack_channel ;;
    description: "States the slack channel shared with customer"
  }

  dimension: corresponding_business_unit {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.corresponding_business_unit ;;
    description: "Product Business Unit"
  }

  dimension: customer_name {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.customer_name ;;
    description: "Defines the customer involved in the issue"
  }

  dimension: customer_type {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.customer_type ;;
    description: "Defines the customer type"
  }

  dimension: customer_country {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.customer_country ;;
    description: "Defines the customer country"
  }

  dimension: question_topic {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.question_topic ;;
    description: "Defines the Issue type"
  }

  dimension: request_detail {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.request_detail ;;
    description: "Free text explaining the issue"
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
