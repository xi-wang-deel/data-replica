view: slack_deel__financial_doc_requests {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_slack_deel.slack_deel__financial_doc_requests
    -- if prod -- analytics.dbt_slack_deel.slack_deel__financial_doc_requests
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
    type: string
    sql: ${TABLE}.channel_message_id ;;
    html: <a href="https://letsdeel.slack.com/archives/C047X16HSAU/p{{ value }}" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Primary Key - hyperlink to slack message"
  }

  dimension: requester_email {
    label: "Requester Email - Submission from"
    type: string
    sql: ${TABLE}.requester_email ;;
    description: "Requester Deel email"
  }

  dimension: department {
    type: string
    sql: ${TABLE}.department ;;
    description: "Requester Department"
  }

  dimension: document_required {
    type: string
    sql: ${TABLE}.document_required ;;
    description: "Document requested in the submission"
  }

  dimension: client_details {
    type: string
    sql: ${TABLE}.client_details ;;
    description: "Client Details (Name, address,country, zip code, tax ID)"
  }

  dimension: contract_admin_link {
    type: string
    sql: ${TABLE}.contract_admin_link ;;
    description: "Contract Admin Link"
  }

  dimension: line_items_on_the_document {
    type: string
    sql: ${TABLE}.line_items_on_the_document ;;
    description: "Line Items on the document (what we are billing for and the amount)"
  }

  dimension: document_currency {
    type: string
    sql: ${TABLE}.document_currency ;;
    description: "Document Currency"
  }

  dimension: document_date_to_be_issued {
    type: string
    sql: ${TABLE}.document_date_to_be_issued ;;
    description: "Document Currency"
  }

  dimension: country_financial_manager_email {
    type: string
    sql: ${TABLE}.country_financial_manager_email ;;
    description: "Country Financial Manager"
  }

  dimension: request_overview {
    type: string
    sql: ${TABLE}.request_overview ;;
    description: "Submission overview details. Request Overview (please providea full explantion for the document needed)"
  }

  dimension: emoji_reactions {
    type: string
    sql: ${TABLE}.emoji_reactions ;;
    description: "Emojis applied to the message"
  }

  dimension_group: created_at {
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
