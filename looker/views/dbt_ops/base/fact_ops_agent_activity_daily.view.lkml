view: fact_ops_agent_activity_daily {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_ops.fact_ops_agent_activity_daily
   -- if prod -- analytics.dbt_ops.fact_ops_agent_activity_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH_WEBB' ;;
## Created date:08/29/24;;
## Updated date:08/29/24;;
## Description: Model to aggregate core Operations agent activity on an agent x daily level.
##              This bring metrics from Jira and Zendesk together;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key of the model, one row per user per day. Uses deel_user_id, jira_user_id, zendesk_user_id, date."
    primary_key: yes
  }

  dimension_group: reporting {
    type: time
    timeframes: [
      date,
      week,
      month
    ]
    sql: ${TABLE}.reporting_date ;;
    description: "Reporting Date"

  }

  dimension: deel_user_id {
    type: number
    sql: ${TABLE}.deel_user_id ;;
    description: "Unique ID of the deel user of the agent"
    group_label: "IDs"
  }

  dimension: zendesk_user_id {
    type: string
    sql: ${TABLE}.zendesk_user_id ;;
    description: "Unique Zendesk user ID of the agent"
    group_label: "IDs"
  }

  dimension: jira_user_id {
    type: string
    sql: ${TABLE}.jira_user_id ;;
    description: "Unique Jira user ID of the agent"
    group_label: "IDs"
  }

  dimension: deel_work_email {
    type: string
    sql: ${TABLE}.deel_work_email ;;
    description: "Deel email address of the agent"
    group_label: "Agent"
  }

  dimension: agent_name {
    type: string
    sql: ${TABLE}.agent_name ;;
    description: "Name of the agent"
    group_label: "Agent"
  }

  dimension: agent_department {
    type: string
    sql: ${TABLE}.agent_department ;;
    description: "Department of the agent"
    group_label: "Agent"
  }

  dimension: agent_team {
    type: string
    sql: ${TABLE}.agent_team ;;
    description: "Team of the agent, extracted from the department"
    group_label: "Agent"
  }

  dimension: agent_job_title {
    type: string
    sql: ${TABLE}.agent_job_title ;;
    description: "Job title of the agent"
    group_label: "Agent"
  }

  dimension: zd_tickets_assigned {
    type: number
    sql: ${TABLE}.zd_tickets_assigned ;;
    description: "Number of Zendesk tickets the agent was assigned to on this day"
    group_label: "ZD Actions"
  }

  dimension: zd_tickets_solved {
    type: number
    sql: ${TABLE}.zd_tickets_finally_solved ;;
    description: "Number of Zendesk tickets the agent solved (and were not reopened again) on this day"
    group_label: "ZD Actions"
  }

  dimension: zd_tickets_with_csat {
    type: number
    sql: ${TABLE}.zd_tickets_with_csat ;;
    description: "Number of Zendesk tickets with CSAT scores on this day"
    group_label: "ZD CSAT"
  }

  dimension: zd_tickets_with_positive_csat {
    type: number
    sql: ${TABLE}.zd_tickets_with_positive_csat ;;
    description: "Number of Zendesk tickets with positive CSAT scores on this day (4 or 5)"
    group_label: "ZD CSAT"
  }

  dimension: zd_tickets_with_neutral_csat {
    type: number
    sql: ${TABLE}.zd_tickets_with_neutral_csat ;;
    description: "Number of Zendesk tickets with neutral CSAT scores on this day (3)"
    group_label: "ZD CSAT"
  }

  dimension: zd_tickets_with_negative_csat {
    type: number
    sql: ${TABLE}.zd_tickets_with_negative_csat ;;
    description: "Number of Zendesk tickets with negative CSAT scores on this day (1 or 2)"
    group_label: "ZD CSAT"
  }

  dimension: zd_tickets_with_qa {
    type: number
    sql: ${TABLE}.zd_tickets_with_qa ;;
    description: "Number of Zendesk tickets with QA evaluations on this day"
    group_label: "ZD QA"
  }

  dimension: zd_tickets_with_passed_qa {
    type: number
    sql: ${TABLE}.zd_tickets_with_passed_qa ;;
    description: "Number of Zendesk tickets with QA evaluations that passed on this day"
    group_label: "ZD QA"
  }

  dimension: zd_handlings {
    type: number
    sql: ${TABLE}.zd_handlings ;;
    description: "Number of times the agent handled Zendesk tickets during this day"
    group_label: "ZD Actions"
  }

  dimension: zd_csat_total {
    type: number
    sql: ${TABLE}.zd_csat_total ;;
    description: "Total of CSAT score for this agent on this day"
    group_label: "ZD CSAT"
  }

  dimension: zd_avg_csat_score {
    type: number
    sql: ${TABLE}.zd_avg_csat_score ;;
    description: "Average CSAT score of Zendesk tickets for this agent on this day"
    group_label: "ZD CSAT"
  }

  dimension: zd_qa_score_total {
    type: number
    sql: ${TABLE}.zd_qa_score_total ;;
    description: "Total of QA scores for this agent on this day"
    group_label: "ZD QA"
  }

  dimension: zd_avg_qa_score {
    type: number
    sql: ${TABLE}.zd_avg_qa_score ;;
    description: "Average QA score for this agent on this day"
    group_label: "ZD QA"
  }

  dimension: jira_issues_assigned {
    type: number
    sql: ${TABLE}.jira_issues_assigned ;;
    description: "Number of Jira issues the agent was assigned to on this day"
    group_label: "Jira Actions"
  }

  dimension: jira_issues_finally_resolved {
    type: number
    sql: ${TABLE}.jira_issues_finally_resolved ;;
    description: "Number of Jira issues resolved (and not reopened) on this day"
    group_label: "Jira Actions"
  }

  dimension: jira_handlings {
    type: number
    sql: ${TABLE}.jira_handlings ;;
    description: "Number of times the agent handled Jira tickets during this day"
    group_label: "Jira Actions"
  }

#}

}
