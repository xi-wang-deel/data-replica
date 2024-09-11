view: slack_deel__support_zd_issue_reporting {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_slack_deel.slack_deel__support_zd_issue_reporting
    -- if prod -- analytics.dbt_slack_deel.slack_deel__support_zd_issue_reporting
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/18/23;;
## Updated date:12/18/23;;
## Description:'Table with all messages sent to support-zendesk-issue-reporting slack channel, daily used by CX operations to manage tasks that require fast action.';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [channel_message_id, issue_category, requester_email, created_at_date
    ]
  }

#}

##################
#---PARAMETERS---#
##################

#{
  parameter: timeframe_picker {
    label: "Date Aggregation"
    group_label: "Parameters"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_ticket_created {
    group_label: "Parameters"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${created_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${created_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${created_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${created_at_quarter})
    END ;;
    description: "Dynamic timeframe allowing date agregation in filters - created_at."
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: channel_message_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.channel_message_id ;;
    html: <a href="https://letsdeel.slack.com/archives/C032M8YMEM6/p{{ value }}" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Primary Key - hyperlink to slack message"
  }

  dimension: people_impacted {
    type: string
    sql: ${TABLE}.people_impacted ;;
    description: "People Impacted Field in Form"
  }

  dimension: issue_category {
    type: string
    sql: ${TABLE}.issue_category ;;
    description: "Issue Category Field in Form"
  }

  dimension: requester_email {
    type: string
    sql: ${TABLE}.requester_email ;;
    description: "Requester Field in Form"
  }

  dimension: shift_manager {
    type: string
    sql: ${TABLE}.shift_manager ;;
    description: "Shift Manager Field in Form"
  }

  dimension: issue_description {
    type: string
    sql: ${TABLE}.issue_description ;;
    description: "Issue Description Field in Form"
  }

  dimension: steps_to_reproduce {
    type: string
    sql: ${TABLE}.steps_to_reproduce ;;
    description: "Steps to Reproduce Field in Form"
  }

  dimension: relevant_links {
    type: string
    sql: ${TABLE}.relevant_links ;;
    description: "Relevant Link Field in Form"
  }

  dimension: emoji_reactions {
    type: string
    sql: ${TABLE}.emoji_reactions ;;
    description: "All Emojis inserted to the thread main message"
  }

  dimension: emoji_handling_process {
    type: string
    sql: ${TABLE}.emoji_handling_process ;;
    html: {% if value == 'eyes'%}
          <b> 👀 Looking <b>
          {% elsif value == 'x'%}
          <b> ❌ Invalid <b>
          {% elsif value == 'repeat'%}
          <b>🔁 Duplicate <b>
          {% elsif value == 'white_check_mark'%}
          <b>✅ Resolved <b>
          {% elsif value == 'ticket'%}
          <b> 🎫 Ticket Created <b>
          {% elsif value == 'alert'%}
          <b> 🚨 Significant Impact <b>
          {% else %}
          <b> No Emoji <b>
          {% endif %}
          ;;
    description: "Handling process associated to the emoji applied to the slack thread"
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
