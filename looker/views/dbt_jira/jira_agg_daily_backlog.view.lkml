view: jira_agg_daily_backlog {
  view_label: "Jira Aggregated Daily Backlog"
  sql_table_name: dbt_jira.fact_jira_agg_daily_backlog ;;

######### DIMENSIONS #############

  dimension: key {
    group_label: "PK"
    hidden: yes
    primary_key: yes
    type: number
    sql: ${TABLE}.key ;;
    description: "Primary Key"
  }

  dimension: issue_id {
    type: number
    sql: ${TABLE}.issue_id ;;
    description: "Issue ID"
  }

  dimension: assignee_id {
    group_label: "Assignee"
    type: number
    hidden: yes
    sql: ${TABLE}.assignee_id ;;
    description: "Agent assigned to the Ticket at EOD"
  }

  dimension_group: calendar_date {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week,
      day_of_month
    ]
    sql: ${TABLE}.d_date ;;
    description: "Calendar Date of the Aggregation"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Status of the ticket at EOD. Statuses Values are defined internally by each project"
  }

  dimension: status_category {
    type: string
    sql: ${TABLE}.status_category ;;
    description: "Status of the ticket at EOD. Allowed Values are common to all projects: To Do, In Progress, Done"
  }

  dimension: team_assigned {
    type: string
    sql: ${TABLE}.team_assigned ;;
    description: "Team Assigned to the ticket at EOD"
  }

  dimension: OPS_SD_SubCategory {
    type: string
    sql: ${TABLE}.ops_sd_subcategory ;;
    description: "Service Desk Custom Category Assigned to the ticket at EOD"
  }

  dimension: assignee {
    group_label: "Assignee"
    type: string
    sql: ${TABLE}.assignee ;;
    description: "Agent assigned to the ticket at EOD"
  }

  dimension: days_since_created {
    type: number
    sql: ${TABLE}.days_since_created ;;
    description: "Days since ticket has been created"
  }

  dimension: is_tpt_sla_breached {
    type: number
    hidden: yes
    sql: ${TABLE}.is_tpt_sla_breached ;;
    description: "Flags if TPT SLA has been breached"
  }


######### CUSTOM DIMENSIONS #############

  dimension: jira_issue_link {
    label: "Jira Link"
    type: string
    sql: ${fact_jira_issues.issue_key} ;;
    html: <a href="http://letsdeel.atlassian.net/browse/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;

  }

  dimension: tpt_sla_breached {
    label: "TPT SLA Breached"
    type: yesno
    sql: ${is_tpt_sla_breached} = 1 ;;
    description: "Flags if ticket is TPT SLA has been breached"
  }

  dimension: older_than_21_days {
    type: yesno
    sql: ${days_since_created} >= 21 ;;
    description: "Flags if ticket is older than 21 days"
  }

######### MEASURES #############

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: count_tpt_breached {
    label: "Count TPT Breached"
    type: count
    filters: [tpt_sla_breached: "Yes"]
    drill_fields: [detail*]
    description: "Count of Backlog with TPT breached"
  }

  measure: count_older_21_days {
    label: "Count Older 21 days"
    type: count
    filters: [older_than_21_days: "Yes"]
    drill_fields: [detail*]
    description: "Count of Backlog older than 21 days"
  }


######### SETS #############
  set: detail {
    fields: [calendar_date_date, jira_issue_link, status_category, status, OPS_SD_SubCategory, assignee, days_since_created, tpt_sla_breached]
  }


  ######### Others #############

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_date {
    type: string
    sql:
          CASE
          WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${calendar_date_date})
          WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${calendar_date_week})
          WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${calendar_date_month})
          WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${calendar_date_quarter})
          END ;;
    description: "Dynamic timeframe allowing date agregation in filters - Calendar Date."
  }


}
