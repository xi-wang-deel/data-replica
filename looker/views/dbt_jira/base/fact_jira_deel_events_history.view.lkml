view: fact_jira_deel__events_history {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_jira.fact_jira_deel__events_history
   -- if prod -- analytics.dbt_jira.fact_jira_deel__events_history
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:05/08/24;;
## Updated date:05/08/24;;
## Description:' Table to track key fields historical changes validity in JIRA and the user that triggered the update. Usecase: monitor and optimize the handling time, response time for resolving JIRA issues within a team by analyzing historical events recorded in the JIRA system to identify patterns and bottlenecks in the workflow. ';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [fact_jira_issues.jira_issue_link, event_category, event_starting_value_name, author_name, event_started_at_time
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_pk_id {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.unique_pk_id ;;
    description: "Primary Key for Changelogs Model."
  }

  dimension: issue_id {
    hidden: yes
    type: number
    sql: ${TABLE}.issue_id ;;
    description: "Is the Database Unique Identifier for each JIRA Issue."
  }

  dimension: event_category {
    type: string
    sql: ${TABLE}.event_category ;;
    description: "Category to identify the event tracked"
  }

  dimension: event_subcategory {
    hidden: yes
    type: string
    sql: ${TABLE}.event_subcategory ;;
    description: "Subcategory event within each category."
  }

  dimension: author_name {
    type: string
    sql: ${TABLE}.author_name ;;
    description: "The name of the user who triggered the event."
  }

  dimension: event_starting_name {
    type: string
    sql: ${TABLE}.event_starting_name ;;
    description: "The name or type of event we are tracking. An events can be a simple field change like for e.g: (status change, assignment change) or can track custom events like for e.g: (Hanlding)."
  }

  dimension: event_starting_value_raw {
    hidden: yes
    type: string
    sql: ${TABLE}.event_starting_value_raw ;;
    description: "Value key assigned to the field."
  }

  dimension: event_starting_value_name {
    type: string
    sql: ${TABLE}.event_starting_value_name ;;
    description: "The value associated with the event. Useful specially for custom events to identify the nature of the starting event."
  }

  dimension: event_ending_name {
    type: string
    sql: ${TABLE}.event_ending_name ;;
    description: "The event type associated with the subsequent event."
  }

  dimension: event_ending_value_raw {
    hidden: yes
    type: string
    sql: ${TABLE}.event_ending_value_raw ;;
    description: "The value associated with the subsequent event."
  }

  dimension: event_ending_value_name {
    type: string
    sql: ${TABLE}.event_ending_value_name ;;
    description: "The Event Name associated with the subsequent event."
  }

  dimension: event_status {
    type: string
    sql: ${TABLE}.event_status ;;
    description: "The status of the JIRA issue for the event."
  }

  dimension: event_assignee {
    type: string
    sql: ${TABLE}.event_assignee ;;
    description: "The assignee of the JIRA issue for the event."
  }

  dimension: event_category_activity_sequence_order {
    hidden: yes
    type: number
    sql: ${TABLE}.event_category_activity_sequence_order ;;
    description: "Specifies the chronological order within an Event Category, based on the time the subevent took place in the Category."
  }

  dimension: event_duration_in_seconds {
    hidden: yes
    type: number
    sql: ${TABLE}.event_duration_in_seconds ;;
    description: "The duration of the event in seconds. Time between event_started_at & event_ended_at."
  }

  dimension: response_time_in_seconds {
    hidden: yes
    type: number
    sql: ${TABLE}.response_time_in_seconds ;;
    description: "The response time (duration between event initiation and response initiation) in seconds."
  }

  dimension: is_event_category_first_activity {
    hidden: yes
    type: yesno
    sql: ${TABLE}.is_event_category_first_activity ;;
    description: "Returns True if the event marks the initial occurrence within its category for the associated JIRA ticket."
  }

  dimension: is_event_category_last_activity {
    hidden: yes
    type: yesno
    sql: ${TABLE}.is_event_category_last_activity ;;
    description: "Returns True if the event marks the last occurrence within its category for the associated JIRA ticket."
  }

  dimension_group: event_started_at {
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
    sql: ${TABLE}.event_started_at ;;
    description: "The timestamp when the event started."
  }

  dimension_group: event_ended_at {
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
    sql: ${TABLE}.event_ended_at ;;
    description: "The timestamp when the event ended."
  }

  dimension_group: response_time_at {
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
    sql: ${TABLE}.response_time_at ;;
    description: "The timestamp when the response was submitted within each event."
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    type: count
    drill_fields: [detail*]
  }

#}

}
