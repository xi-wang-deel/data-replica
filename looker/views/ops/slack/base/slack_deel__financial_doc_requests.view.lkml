view: slack_deel__financial_doc_requests {
  sql_table_name:
    -- if dev -- @{dev_DATABASE}.@{slack_SCHEMA}.slack_deel__financial_doc_requests
    -- if prod -- @{prod_DATABASE}.@{slack_SCHEMA}.slack_deel__financial_doc_requests
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:11/06/23;;
## Updated date:11/06/23;;
## Description:'Table with all messages sent to Onboarding fast lane slack channel, daily used by operations to manage tasks that require fast action.';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [channel_message_id, created_at_time, requester_email, department, country_financial_manager_email, document_required, client_details, contract_admin_link, line_items_on_the_document, document_currency
            , document_date_to_be_issued, request_overview
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: channel_message_id {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.channel_message_id ;;
    html: <a href="https://letsdeel.slack.com/archives/C047X16HSAU/p{{ value }}" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Primary Key - hyperlink to slack message"
  }

  dimension: requester_email {
    label: "Requester Email - Submission from"
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.requester_email ;;
    description: "Requester Deel email"
  }

  dimension: department {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.department ;;
    description: "Requester Department"
  }

  dimension: document_required {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.document_required ;;
    description: "Document requested in the submission"
  }

  dimension: client_details {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.client_details ;;
    description: "Client Details (Name, address,country, zip code, tax ID)"
  }

  dimension: contract_admin_link {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.contract_admin_link ;;
    description: "Contract Admin Link"
  }

  dimension: line_items_on_the_document {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.line_items_on_the_document ;;
    description: "Line Items on the document (what we are billing for and the amount)"
  }

  dimension: document_currency {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.document_currency ;;
    description: "Document Currency"
  }

  dimension: document_date_to_be_issued {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.document_date_to_be_issued ;;
    description: "Document Currency"
  }

  dimension: country_financial_manager_email {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.country_financial_manager_email ;;
    description: "Country Financial Manager"
  }

  dimension: request_overview {
    group_label: "1 - Requests Details"
    type: string
    sql: ${TABLE}.request_overview ;;
    description: "Submission overview details. Request Overview (please providea full explantion for the document needed)"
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
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
