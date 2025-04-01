view: fact_deel_ai_wiki_sop_gaps_alerts {
  sql_table_name:
   -- if dev -- dev_analytics.data_science.fact_deel_ai_wiki_sop_gaps_alerts
   -- if prod -- analytics.data_science.fact_deel_ai_wiki_sop_gaps_alerts
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:02/18/25;;
## Updated date:02/18/25;;
## Description:'Reporting raw.data_science.deel_ai_sop_gaps_alerts';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: pk {
    label: "Case ID"
    group_label: "1 - Case Details"
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.pk ;;
    description: "Primary key uniquely identifying each flagged SOP gap alert."
  }

  dimension: conversation_id {
    label: "Conversation ID"
    group_label: "1 - Case Details"
    type: string
    sql: ${TABLE}.conversation_id ;;
    html: <a href="https://wiki.deel.network/a/ai-conversations?conversation={{ value }}" target="_blank"><img src="https://deel-website-media-prod.s3.amazonaws.com/chat_13872841a6.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Unique identifier for the conversation where the AI detected a missing SOP or SOP gap."
  }

  dimension: user_slack_id {
    label: "User Slack ID"
    group_label: "2 - User Details"
    type: string
    sql: ${TABLE}.user_slack_id ;;
    html: <a href="https://letsdeel.slack.com/team/{{ value }}" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Slack ID of the user who initiated the conversation where the SOP gap was detected."
  }

  dimension: manager_slack_id {
    label: "Manager Slack ID"
    group_label: "2 - User Details"
    type: string
    sql: ${TABLE}.manager_slack_id ;;
    html: <a href="https://letsdeel.slack.com/team/{{ value }}" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Slack ID of the manager responsible for the user, if applicable."
  }

  dimension: user_department {
    label: "User Department"
    group_label: "2 - User Details"
    type: string
    sql: ${TABLE}.user_department ;;
    description: "Department of the user who raised the question that triggered the SOP gap alert."
  }

  dimension: questions {
    label: "Questions"
    group_label: "1 - Case Details"
    type: string
    sql: ${TABLE}.questions ;;
    description: "Text of the questions asked by the user that led to the AI detecting an SOP gap."
  }

  dimension: country {
    label: "Country"
    group_label: "1 - Case Details"
    type: string
    sql: ${TABLE}.country ;;
    description: "Country associated with the raised question."
  }

  dimension: link {
    label: "Link"
    group_label: "1 - Case Details"
    type: string
    sql: ${TABLE}.link ;;
    description: "Link to the conversation or relevant documentation related to the SOP gap."
  }

  dimension: user_name {
    label: "User Name"
    group_label: "2 - User Details"
    type: string
    sql: ${TABLE}.user_name ;;
    description: "Name of the user who initiated the flagged conversation."
  }

  dimension: required_sop_name {
    label: "Required SOP Name"
    group_label: "1 - Case Details"
    type: string
    sql: ${TABLE}.required_sop_name ;;
    description: "Name of the missing or required SOP identified by the AI during the conversation."
  }

  dimension_group: created_at {
    label: "Created"
    group_label: "0 - Created At Timeframes"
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
    description: "Timestamp indicating when the conversation took place and the SOP gap was flagged."
  }

  dimension_group: saved_at {
    label: "Saved"
    group_label: "0 - Saved At Timeframes"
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
    sql: ${TABLE}.saved_at ;;
    description: "Timestamp indicating when the flagged SOP gap alert was stored in the system."
  }

#}

}
