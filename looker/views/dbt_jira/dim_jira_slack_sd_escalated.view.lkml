with base as (
    select
    escalated_at,
    message,
    split_part(message,'Ticket:',1)  as sla_breached,
    split_part(split_part(message,'Ticket:',2),char(10) ,1) as ticket,
    split_part(split_part(message,'Request:',2),char(10) ,1) as request,
    split_part(split_part(message,'JIRA ticket:',2),char(10) ,1) as assignee_of_jira_ticket,
    split_part(split_part(message,'Assignee team:',2),char(10) ,1) as assignee_team,
    split_part(split_part(message,'Escalator:',2),char(10) ,1) as escalator,
    case
        when message ilike '%SLA Breached%' then split_part(message, 'Request', 1)
        else message
    end as test
    from
    {{ source('api','service_desk_escalations') }}
)

select
    escalated_at,
    --message,
    ticket,
    request,
    assignee_of_jira_ticket,
    assignee_team,
    escalator,
    case
        when test ilike '%Ticket: O%' then rpad(split_part(test,'Ticket: ',2),10)
        else split_part(split_part(right(replace(replace(replace(replace(test,'?','>'),'.','>'),'%','>'),'#','>'), charindex('/', reverse(test)) - 1),'>',1),'Request',1)
    end as jira_issue_key
from
    base;
white_check_mark
eyes
raised_hands







Javier
  12:16 PM
view: dim_jira_slack_sd_escalated {
    sql_table_name: "DBT_JIRA"."DBT_JIRA"."DIM_JIRA_SLACK_SD_ESCALATED"

      ;;

  dimension_group: escalated{
    type: time
    timeframes: [
      raw,
      time,
      hour,
      hour_of_day,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."ESCALATED_AT" ;;
  }

  dimension: issue_key {
    type: string
    sql: ${TABLE}."JIRA_ISSUE_KEY"  ;;
    description: "Project Key & Ticket ID number in Jira"
  }

  dimension: jira_issue_link {
    type: string
    sql: ${TABLE}."JIRA_ISSUE_KEY"  ;;
      html: <a href="http://letsdeel.atlassian.net/browse/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
      label: "View in Jira"
  }

  dimension: zd_ticket_id {
    type: string
    hidden: yes
    sql: ${TABLE}."ZD_TICKET_ID"  ;;
    description: "Project Key & Ticket ID number in Jira"
  }

  dimension: message {
    type: string
    hidden:yes
    sql: ${TABLE}."MESSAGE"  ;;
    description: "Slack Message"
  }

  dimension: ticket {
    type: string
    hidden:yes
    sql: ${TABLE}."TICKET"  ;;
    description: "Ticket in Message"
  }

  dimension: request {
    type: string
    sql: ${TABLE}."REQUEST"  ;;
    description: "Request in Message"
  }

  dimension: assignee_of_jira_ticket {
    type: string
    sql: ${TABLE}."ASSIGNEE_OF_JIRA_TICKET"  ;;
    description: "Assignee in Message"
  }

  dimension: assignee_team {
    type: string
    sql: ${TABLE}."ASSIGNEE_TEAM"  ;;
    description: "Assignee Team in Message"
  }

  dimension: assignee_title {
    type: string
    sql: ${TABLE}."ASSIGNEE_RIPPLING_TITLE"  ;;
    description: "Assignee Team in Message"
  }

  dimension: assignee_department {
    type: string
    sql: ${TABLE}."ASSIGNEE_RIPPLING_DEPARTMENT"  ;;
    description: "Assignee Department"
  }

  dimension: escalator {
    type: string
    sql: ${TABLE}."ESCALATOR"  ;;
    description: "Escalator in Message"
  }

  dimension: escalator_title {
    type: string
    sql: ${TABLE}."ESCALATOR_RIPPLING_TITLE"  ;;
    description: "Escalator Team"
  }

  dimension: escalator_department {
    type: string
    sql: ${TABLE}."ESCALATOR_RIPPLING_DEPARTMENT"  ;;
    description: "Escalator Department"
  }

#############   MEASURES ##########

  measure: count {
    type: count
    drill_fields: [issue_detail*]
  }

  set: issue_detail {
    fields: [fact_jira_issues.jira_issue_link, fact_jira_issues.issue_summary, fact_jira_issues.OPS_SD_SubCategory, fact_jira_issues.issue_type, fact_jira_issues.status_name, fact_jira_issues.status_category, fact_jira_issues.priority, fact_jira_issues.issue_category, fact_jira_issues.team_handling, fact_jira_issues.assignee, fact_jira_issues.project_name, fact_jira_issues.created_day_time, escalated_time]
  }
}