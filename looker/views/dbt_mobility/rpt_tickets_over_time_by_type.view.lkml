view: mobility_tickets_over_time_by_type {
    sql_table_name:
        -- if dev -- dev_analytics.dbt_mobility.rpt_tickets_over_time_by_type
        -- if prod -- analytics.dbt_mobility.rpt_tickets_over_time_by_type
    ;;

  dimension: unique_key {
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  dimension: id {
    type: string
    sql: ${TABLE}."ID" ;;
    label: "Request ID"
  }

  dimension: applicant_id {
    type: string
    sql: ${TABLE}."APPLICANT_ID" ;;
  }

  dimension: contract_id {
    type: string
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension_group: created {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    datatype: date
    sql: ${TABLE}."CREATED_DATE" ;;
  }

  dimension_group: closed {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CLOSE_DATE" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
    description: "Is the ticket Jira or Platform"
  }

  dimension: process {
    type: string
    sql: ${TABLE}."PROCESS_TYPE" ;;
    description: "Type of request (VIA, WAV, Visa...)"
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: project_key {
    type: string
    sql: ${TABLE}."PROJECT_KEY" ;;
  }

  dimension: ticket_url {
    type: string
    sql: ${TABLE}."TICKET_URL" ;;
  }

  dimension: reporter_name {
    type: string
    sql: ${TABLE}."REPORTER_NAME" ;;
  }

  dimension: agent_name {
    type: string
    sql: ${TABLE}."AGENT_NAME" ;;
  }

  dimension: agent_email {
    type: string
    sql: ${TABLE}."AGENT_EMAIL" ;;
  }

#### MEASURES ####

  measure: count {
    type: count
    drill_fields: [drills*]
  }

  measure: count_jira {
    type: count
    filters: [type: "jira"]
    drill_fields: [drills*]
    description: "Number of Jira tickets"
  }

  measure: count_platform {
    type: count
    filters: [type: "platform"]
    drill_fields: [drills*]
    description: "Number of Platform tickets"
  }

#### SETS ####

set: drills {
  fields: [id, type, process, status, project_key, reporter_name, ticket_url, created_date, closed_date , fact_jira_issues.id, fact_jira_issues.assignee, fact_jira_issues.issue_summary, fact_jira_issues.issue_type,
      fact_jira_issues.issue_description, fact_jira_issues.all_countries, fact_jira_issues.gm_country , fact_jira_issues.gm_contract_id ,
      fact_jira_issues.gm_request_type , fact_jira_issues.gm_request_subtype , fact_jira_issues.gm_visa_type_array , fact_jira_issues.created_day_date ]
}

}
