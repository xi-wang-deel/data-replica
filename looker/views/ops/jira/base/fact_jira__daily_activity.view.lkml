view: fact_jira__daily_activity {
  label: "JIRA Daily Activity"
  sql_table_name:
    -- if dev -- dev_analytics.jira.fact_jira__daily_activity
    -- if prod -- analytics.jira.fact_jira__daily_activity
    ;;
##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/23;;
## Updated date:12/14/23;;
## Description:' JIRA Actionable Issues (not Solved) aggregated by Calendar Date for OPS monitoring - Project Falcon. ';;

#}

##################
#------SETS------#
##################

#{

#}

##################
#---DIMENSIONS---#
##################

#{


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
    description: "Is the Database Unique Identifier for each JIRA Issue."
  }

  dimension: assignee_id {
    group_label: "Assignee"
    type: string
    hidden: yes
    sql: ${TABLE}.assignee_id ;;
    description: "The account ID of the user, which uniquely identifies the user across all Atlassian products."
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Status of the Issue at end of day (EOD). Statuses Values are defined internally by each project"
  }

  dimension: status_category {
    type: string
    sql: ${TABLE}.status_category ;;
    description: "Status Category of the Issue at end of day (EOD). Allowed Values are common to all projects: To Do, In Progress, Done"
  }

  dimension: team_assigned {
    type: string
    sql: ${TABLE}.team_assigned ;;
    description: "Team Assigned to the Issue at end of day (EOD) - Team Owning the request"
  }

  dimension: OPS_SD_SubCategory {
    type: string
    sql: ${TABLE}.ops_sd_subcategory ;;
    description: "Service Desk Custom Category Assigned to the ticket at end of day (EOD)"
  }

  dimension: assignee {
    group_label: "Assignee"
    type: string
    sql: ${TABLE}.assignee ;;
    description: "Agent assigned to the Issue at end of day (EOD)"
  }

  dimension: assignee_email {
    group_label: "Assignee"
    type: string
    hidden: yes
    sql: ${TABLE}.assignee_email ;;
    description: "Email of the Agent assigned to the Issue at end of day (EOD)"
  }

  dimension: date_day_number {
    type: number
    hidden: yes
    sql: ${TABLE}.d_day_number ;;
    description: "Month Day number"
  }

  dimension: days_since_created {
    type: number
    sql: ${TABLE}.days_since_created ;;
    description: "Custom calculation for unresolved issues: days between creation until now. "
  }

  dimension: linked_oshd_what_is_lacking_escalation_reasons {
    type: string
    sql: ${TABLE}.linked_oshd_what_is_lacking_escalation_reasons ;;
    label: "Linked OSHD Escalation Reasons"
    description: "Array containing the reasons for escalation in the linked OSHD issues, if applicable."
  }

  dimension: is_tpt_sla_breached {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_tpt_sla_breached ;;
    description: "True if Total Processing Time SLA was breach already Breached at that point in Time."
  }

  dimension: is_created {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_created ;;
    description: "True if Ticket is created at that point in Time."
  }

  dimension: is_reopened {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_reopened ;;
    description: "True if Ticket is reopened at that point in Time."
  }

  dimension: is_backlog {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_backlog ;;
    description: "True if Ticket is considered backlog at that point in Time."
  }

  dimension: is_solved {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_solved ;;
    description: "True if Ticket is solved at that point in Time."
  }


  dimension_group: calendar_date {
    type: time
    timeframes: [
      raw,
      date,
      day_of_week,
      week,
      month
    ]
    sql: ${TABLE}.d_date ;;
    description: "Calendar Date of the Aggregation"
  }

#}


##################
#----MEASURES----#
##################

#{

#}

}
