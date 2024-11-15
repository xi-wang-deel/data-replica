include: "../base/zendesk_support_deel__events_history.view.lkml"
view: +zendesk_support_deel__events_history {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH WEBB' ;;
## Created date:10/05/24;;
## Updated date:10/05/24;;
## Description:' 'Events History Metrics Extended;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [tickets.ticket_link, ticket_id, event_started_at_time, event_starting_value_name, event_ended_at_time, event_ending_value_name, response_at_time, avg_hs_to_response]
  }

  set: detail2 {
    fields: [tickets.ticket_link, event_starting_value_name]
  }

  set: cx_response_detail {
    fields: [
      tickets.ticket_link,
      event_started_at_time,
      event_assigned_agent_id,
      cx_ticket_status,
      response_at_time,
      event_ended_at_time,
      response_time_in_minutes,
      action_time_in_minutes
    ]
  }

  set: status_set {
    fields: [
      ticket_id,
      event_starting_name,
      event_starting_value_name,
      event_ending_name,
      event_ending_value_name,
      author_name,
      author_role,
      event_assigned_group,
      event_assigned_group_category,
      event_ticket_status,
      event_subcategory,
      event_duration_in_seconds,
      response_time_in_seconds,
      is_agent_ooo,
      is_automation_author,
      is_cx_volume,
      event_started_at_raw,
      event_started_at_date,
      event_started_at_week,
      event_started_at_month,
      event_ended_at_raw,
      event_ended_at_date,
      event_ended_at_week,
      event_ended_at_month,
      response_at_raw,
      response_at_date,
      response_at_week,
      response_at_month
    ]
  }

  set: handling_set {
    fields: [
      ticket_id,
      event_starting_name,
      event_starting_value_name,
      event_ending_name,
      event_ending_value_name,
      author_name,
      author_role,
      event_assigned_group,
      event_assigned_group_category,
      event_ticket_status,
      event_subcategory,
      event_duration_in_seconds,
      response_time_in_seconds,
      is_agent_ooo,
      is_automation_author,
      event_started_at_raw,
      event_started_at_date,
      event_started_at_week,
      event_started_at_month,
      event_ended_at_raw,
      event_ended_at_date,
      event_ended_at_week,
      event_ended_at_month,
      response_at_raw,
      response_at_date,
      response_at_week,
      response_at_month
    ]
  }


 # set: all_fields_1 {
 #   fields: [event_history_unique_id, ticket_id, event_assigned_agent_id, event_assigned_group_id,
 #     tickets_field_history_unique_id, event_category, event_starting_name, event_starting_value_name,
 #     event_ending_name, event_ending_value_name, author_name, author_role, event_assigned_group,
 #     event_assigned_group_category, event_ticket_status, event_subcategory, event_category_activity_rank,
 #     event_duration_in_seconds, response_time_in_seconds, is_event_category_first_activity,
 #     is_event_category_last_activity, is_agent_ooo, is_cx_volume, event_started_at_raw, event_started_at_time, event_started_at_hour_of_day,
 #     event_started_at_date, event_started_at_week, event_started_at_month, event_started_at_quarter, event_started_at_year,
 #     event_ended_at_raw, event_ended_at_time, event_ended_at_date, event_ended_at_time, event_ended_at_week,
 #     event_ended_at_month, event_ended_at_quarter, event_ended_at_year,
 #     response_at_raw, response_at_time, response_at_date, response_at_week, response_at_month,
 #     response_at_quarter, response_at_year,
 #     count, date_selector, response_time_threshold_in_minutes, response_time_threshold_in_hours, response_time_threshold_in_days,
 #     event_action_at_raw, event_action_at_time, event_action_at_date, event_action_at_week, event_action_at_month,
 #     action_time_in_seconds, action_time_in_minutes, action_time_in_hours, is_responded_to,
 #     event_duration_minutes_formatted, event_duration_in_minutes, event_duration_in_hours, event_duration_in_days,
 #     response_time_in_minutes_formatted, response_time_in_minutes, response_time_in_hours, response_time_in_days,
 #     cx_volume_status, is_cx_new_volume, is_cx_reopened_volume, is_cx_volume_rt_higher_2m, is_response_time_higher_than_threshold, is_cx_volume_rt_higher_8hs, is_cx_volume_rt_higher_24hs, cx_ticket_status, count_status_changes, count_assignee_changes, count_handlings, count_unique_reopened_tickets, count_cx_volume, count_cx_new_volume, count_cx_reopened_volume, count_new_tickets_rt_breach_higher_2m, count_tickets_breach_rt_threshold, pct_tickets_breach_rt_threshold, count_new_tickets_rt_breach_higher_8hs, count_reopened_tickets_rt_breach_higher_24hs, pct_new_tickets_breach_frt_higher_2m, pct_new_tickets_breach_frt_higher_8hs,
 #     count_distinct_tickets, avg_minutes_to_handle, median_minutes_to_handle, avg_hs_to_handle, median_hs_to_handle,
 #     avg_hs_to_response, median_hs_to_response,
 #     avg_minutes_to_action, median_minutes_to_action, count_distinct_event_dates, count_distinct_agents, count_distinct_assigned_agents,
 #     is_updated_following_7_days, is_updated_last_14_days, is_updated_last_7_weeks, is_updated_last_7_days, is_cx_updated_last_7_days, is_cx_updated_following_7_days, is_cx_updated_last_14_days, is_cx_updated_last_7_weeks
#
 #     ]
 # }
#
 # set: status_specific_fields {
 #   fields: [cx_volume_status, is_cx_new_volume, is_cx_reopened_volume, is_cx_volume_rt_higher_2m, is_response_time_higher_than_threshold, is_cx_volume_rt_higher_8hs, is_cx_volume_rt_higher_24hs, cx_ticket_status, count_status_changes, count_assignee_changes, count_unique_reopened_tickets, count_cx_volume, count_cx_new_volume, count_cx_reopened_volume, count_new_tickets_rt_breach_higher_2m, count_tickets_breach_rt_threshold, pct_tickets_breach_rt_threshold, count_new_tickets_rt_breach_higher_8hs, count_reopened_tickets_rt_breach_higher_24hs, pct_new_tickets_breach_frt_higher_2m, pct_new_tickets_breach_frt_higher_8hs
 #     ]
 # }

#}

##################
#---PARAMETERS---#
##################

#{

  parameter: date_selector {
    type: date_time
    description: "Use this field to select a date to filter results by."
  }

  parameter: response_time_threshold_in_minutes {
    type: number
    group_label: "Response Time Thresholds"
    label: "1 - Response Time Threshold (Minutes)"
    description: "Enter the threshold for response time in minutes. Please input an integer value."
  }

  parameter: response_time_threshold_in_hours {
    type: number
    group_label: "Response Time Thresholds"
    label: "2 - Response Time Threshold (Hours)"
    description: "Enter the threshold for response time in hours. Please input an integer value."
  }

  parameter: response_time_threshold_in_days {
    type: number
    group_label: "Response Time Thresholds"
    label: "3 - Response Time Threshold (Days)"
    description: "Enter the threshold for response time in days. Please input an integer value."
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension_group: event_action_at {
    label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Action At"
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    sql: coalesce(${response_at_raw}, ${event_ended_at_raw}) ;;
    description: "If there was a response, then response_at time, otherwise event_ended_at time"
  }

  dimension: action_time_in_seconds {
    group_label: "Action Time"
    group_item_label: "Seconds"
    type: number
    sql: coalesce(${response_time_in_seconds}, ${event_duration_in_seconds}) ;;
    description: "Seconds from beginning of the event until the next thing happened (response or event ended at)"
  }

  dimension: action_time_in_minutes {
    group_label: "Action Time"
    group_item_label: "Minutes"
    type: number
    value_format_name: duration_minutes
    sql: ${action_time_in_seconds}/ 60.0 ;;
    description: "Minutes between event started & first action (response or event ended)"
  }

  dimension: action_time_in_hours {
    group_label: "Action Time"
    group_item_label: "Hours"
    type: number
    value_format_name: duration_hours
    sql: ${action_time_in_seconds}/ 3600.0 ;;
    description: "Hours between event started & first action (response or event ended)"
  }

  dimension: is_responded_to {
    type: yesno
    sql: ${response_at_raw} is not null ;;
    description: "True if the handling contains an agent response"
  }

  dimension: event_duration_minutes_formatted {
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Duration"
    group_item_label: "HH:MM:SS"
    type: number
    sql: ${event_duration_in_seconds}/ 86400.0 ;;
    description: "Time between event started & event ended formatted like HH:MM:SS"
    value_format: "[hh]:mm:ss"
  }

  dimension: event_duration_in_minutes {
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Duration"
    group_item_label: "Minutes"
    type: number
    value_format_name: duration_minutes
    sql: ${event_duration_in_seconds}/ 60.0 ;;
    description: "Minutes between event started & event ended"
  }

  dimension: event_duration_in_hours {
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Duration"
    group_item_label: "Hours"
    type: number
    sql: ${event_duration_in_seconds}/ 3600.0 ;;
    description: "Hours between event started & event ended"
    value_format_name: duration_hours
  }

  dimension: event_duration_in_days {
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Duration"
    group_item_label: "Days"
    type: number
    value_format_name: decimal_1
    sql: ${event_duration_in_seconds}/ 86400.0 ;;
    description: "Days between event started & event ended"
  }

  dimension: response_time_in_minutes_formatted {
    group_label: "Response Time"
    group_item_label: "HH:MM:SS"
    type: number
    value_format: "[hh]:mm:ss"
    sql: ${response_time_in_seconds}/ 86400.0 ;;
    description: "Time between event started & response time formatted like HH:MM:SS"
  }

  dimension: response_time_in_minutes {
    group_label: "Response Time"
    group_item_label: "Minutes"
    type: number
    value_format_name: decimal_0
    sql: ${response_time_in_seconds}/ 60.0 ;;
    description: "Minutes between event started & response time"
  }

  dimension: response_time_in_hours {
    group_label: "Response Time"
    group_item_label: "Hours"
    type: number
    value_format_name: duration_hours
    sql: ${response_time_in_seconds}/ 3600.0 ;;
    description: "Hours between event started & response time"
  }

  dimension: response_time_in_days {
    group_label: "Response Time"
    group_item_label: "Days"
    type: number
    value_format_name: decimal_1
    sql: ${response_time_in_seconds}/ 86400.0 ;;
    description: "Days between event started & response time"
  }

  dimension: cx_volume_status {
    type: string
    sql:  ${cx_volume_type} ;;
    description: "Indicates the type of CX volume. This is only filled if is_cx_volume is true, so the same conditions apply.
        The volume events are then categorised into the following
        - new: when the ticket is first opened
        - opened_from_hold: when the ticket has been reopened from hold
        - reopened_by_end_user: when the user who reopened the ticket is an end user
        - opened_by_agent: when the user who reopened the ticket is an agent
        - opened_by_jira: when the user who reopened the ticket is Automation for JIRA, JIRA Admin, Deel Support
        - reopened_ai_thank_you: when the ai-thank-you tag is added as the ticket is moved to open

        Only volume types that start with 'reopened' are considered as actual reopenings, as these were by end users."
    group_label: "CX dimensions"
  }

  dimension: is_cx_new_volume {
    type: yesno
    sql:  ${is_cx_volume} = true and ${event_starting_value_name} = 'first_opened';;
    description: "Is CX New volume"
    group_label: "CX dimensions"
  }

  dimension: is_cx_reopened_volume {
    type: yesno
    sql:  ${is_cx_volume} = true and ${event_starting_value_name} = 'reopened';;
    description: "Is CX reopened volume"
    group_label: "CX dimensions"
  }

  dimension: is_cx_volume_rt_higher_2m {
    hidden: yes
    type: yesno
    sql: ${is_cx_volume} = true and (${action_time_in_minutes}>2) ;;
    description: "True if response time for CX Interaction is higher than 2 minutes"
  }

  dimension: is_response_time_higher_than_threshold {
    hidden: yes
    type: yesno
    sql: ${is_cx_volume} = true and (${action_time_in_minutes} > coalesce({% parameter response_time_threshold_in_minutes %}, {% parameter response_time_threshold_in_hours %}*60, {% parameter response_time_threshold_in_days %}*24*60)) ;;
    description: "True if response time for CX Interaction is higher than threshold Parameter"
  }

  dimension: is_cx_volume_rt_higher_8hs {
    hidden: yes
    type: yesno
    sql: ${is_cx_volume} = true and (${action_time_in_hours}>8) ;;
    description: "True if response time for CX Interaction is higher than 8 hours"
  }

  dimension: is_cx_volume_rt_higher_24hs {
    group_label: "CX dimensions"
    type: yesno
    sql: ${is_cx_volume} = true and (${action_time_in_hours}>24)  ;;
    description: "True if response time for a reopened CX Interaction is higher than 24 hours"
  }

  dimension: cx_ticket_status {
    group_label: "CX dimensions"
    type: string
    sql: case
          when ${is_cx_new_volume} then 'new'
          when ${is_cx_reopened_volume} then 'reopened'
        end ;;
    description: "Replicating previous ticket status logic. 'New' if the ticket was only just opened, otherwise 'reopened'"
  }

  #dimension_group: agent_cohort_week_number {
  #  type: duration
  #  intervals: [week]
  #  sql_start: ${agent.agent_cohort_starting_flag_raw};;
  #  sql_end: ${event_started_at_raw};;
  #  description: "The week age between the Agent finished Oboarding and the tickets creation"
  #}
#}

##################
#---MEASURES---  #
##################

#{

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: count_status_changes {
    description: "Count the number of status changes"
    type: count
    filters: [event_category: "status"]
    drill_fields: [detail*]
  }

  measure: count_assignee_changes {
    description: "Count the number of assignee changes"
    type: count
    filters: [event_category: "assign"]
    drill_fields: [detail*]
  }

  measure: count_handlings {
    description: "Count the number of status changes"
    type: count
    filters: [event_category: "handling"]
    drill_fields: [detail*]
  }

  measure: count_distinct_tickets {
    label: "Count Distinct Tickets"
    type: count_distinct
    sql: ${ticket_id} ;;
    drill_fields: [detail*]
    description: "Count distinct tickets IDs"
  }

  measure: count_unique_reopened_tickets {
    label: "Distinct Tickets Count Reopened"
    type: count_distinct
    sql: case when ${event_starting_value_name} = 'reopened' then ${ticket_id} end;;
    drill_fields: [detail*]
    description: "Count tickets considered that have been opened after being 'hold' or 'solved' as 'reopened' - Owner: Yoav Le Ran"
  }

  measure: count_cx_volume {
    label: "CX Volume"
    group_label: "CX measures"
    type: count_distinct
    sql: ${tickets_field_history_unique_id};;
    filters: [
      is_cx_volume: "yes"
    ]
    drill_fields: [detail*]
    description: "Count number of CX ticket openings. See 'is_cx_volume' description for details"
  }

  measure: count_cx_new_volume {
    type: count_distinct
    group_label: "CX measures"
    filters:  [is_cx_new_volume: "yes"]
    sql: ${tickets_field_history_unique_id} ;;
    drill_fields: [detail*]
    description: "Count tickets considered as new in an CX Interaction"
  }

  measure: count_cx_reopened_volume {
    type: count_distinct
    group_label: "CX measures"
    filters:  [is_cx_reopened_volume: "yes"]
    sql: ${tickets_field_history_unique_id};;
    description: "Count tickets considered as reopened in an CX Interaction"
  }

  measure: count_end_user_reopened_volume {
    type: count_distinct
    group_label: "CX measures"
    filters:  [is_cx_reopened_volume: "yes", cx_volume_status: "Reopened - end_user"]
    sql: ${tickets_field_history_unique_id};;
    description: "Count tickets considered as reopened by the end user (from solved) in an CX Interaction"
  }

  measure: count_new_tickets_rt_breach_higher_2m {
    type: count_distinct
    label: "Count New Tickets Breach RT in Chats (More than 2m) "
    group_label: "CX measures"
    filters:  [is_cx_volume_rt_higher_2m: "Yes", is_cx_new_volume: "Yes"]
    sql: ${ticket_id} ;;
    drill_fields: [cx_response_detail*]
    description: "Count new tickets where response time for CX Interaction is higher than 2 minutes"
  }

  measure: count_tickets_breach_rt_threshold {
    type: count_distinct
    label: "Count Tickets Breach RT Threshold Parameter"
    group_label: "CX measures"
    filters:  [is_response_time_higher_than_threshold: "Yes"]
    sql: ${ticket_id} ;;
    drill_fields: [cx_response_detail*]
    description: "Count tickets where response time for CX Interaction is higher than threshold Parameter"
  }

  measure: pct_tickets_breach_rt_threshold {
    type: number
    label: "% Tickets Breach RT Threshold Parameter "
    group_label: "CX measures"
    value_format_name: percent_2
    sql: ${count_tickets_breach_rt_threshold}/nullif(${count_cx_volume},0);;
    drill_fields: [cx_response_detail*]
    description: "Percentage of tickets where response time for CX Interaction is higher than threshold Parameter"
  }

  measure: count_new_tickets_rt_breach_higher_8hs {
    type: count_distinct
    label: "Count new Tickets Breach RT in Emails (More than 8hs) "
    group_label: "CX measures"
    filters:  [is_cx_volume_rt_higher_8hs: "Yes", is_cx_new_volume: "Yes"]
    sql: ${ticket_id} ;;
    drill_fields: [cx_response_detail*]
    description: "Count new tickets where response time for CX Interaction is higher than 8 hours"
  }

  measure: count_reopened_tickets_rt_breach_higher_24hs {
    type: count_distinct
    label: "Count Reopened Tickets Breach RT in Emails (More than 24hs) "
    group_label: "CX measures"
    filters:  [is_cx_volume_rt_higher_24hs: "Yes", is_cx_reopened_volume: "Yes"]
    sql: ${ticket_id} ;;
    drill_fields: [cx_response_detail*]
    description: "Count reopened tickets where response time for CX Interaction is higher than 24 hours"
  }

  measure: avg_hs_to_handle {
    type: average
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Duration"
    label: "{% assign words = _view._name | split: '_' %} Average hours in {{ words[-1] | capitalize }}"
    sql: ${event_duration_in_hours};;
    drill_fields: [detail*]
    description: "{% assign words = _view._name | split: '_' %} Average Hours between ticket {{ words[-1] }} started & {{ words[-1] }} ended
    Calculates the time duration between:
    A) Moment an agent is assigned or the ticket status changes
    B) Until the ticket's status is changed or ticket is reassigned"
    value_format_name: duration_hours
  }

  measure: median_hs_to_handle {
    type: number
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Duration"
    label: "{% assign words = _view._name | split: '_' %} Median hours in {{ words[-1] | capitalize }}"
    sql: median(${event_duration_in_hours});;
    drill_fields: [detail*]
    description: "{% assign words = _view._name | split: '_' %} Median Hours between ticket {{ words[-1] }} started & {{ words[-1] }} ended"
    value_format_name: duration_hours
  }

  measure: avg_hs_to_response {
    type: average
    value_format: "[hh]:mm:ss"
    group_label: "Time to Response"
    label: "Average hs to Response"
    sql: (${response_time_in_minutes_formatted});;
    drill_fields: [detail*]
    tags: ["Relevant KPI", "Time Processing"]
    description: "{% assign words = _view._name | split: '_' %} Average Hours between ticket {{ words[-1] }} started & Response
    Calculates the time duration between:
    A) Moment an agent is assigned to a ticket or the ticket status changes
    B) Until the agent responds publicly in the ticket"
  }

  measure: median_hs_to_response {
    type: number
    value_format: "[hh]:mm:ss"
    group_label: "Time to Response"
    label: "Median hs to Reponse"
    sql: median(${response_time_in_minutes_formatted});;
    drill_fields: [detail*]
    description: "{% assign words = _view._name | split: '_' %} Median Hours between ticket {{ words[-1] }} started & Response"
  }

  measure: avg_minutes_to_handle {
    type: average
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Duration"
    label: "{% assign words = _view._name | split: '_' %} Average minutes in {{ words[-1] | capitalize }}"
    sql: ${event_duration_in_minutes};;
    drill_fields: [detail*]
    description: "{% assign words = _view._name | split: '_' %} Average minutes between ticket {{ words[-1] }} started & {{ words[-1] }} ended
    Calculates the time duration between:
    A) Moment an agent is assigned or the ticket status is changes
    B) Until the ticket's status is changed or ticket is reassigned"
    value_format_name: duration_minutes
  }

  measure: median_minutes_to_handle {
    type: number
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Duration"
    label: "{% assign words = _view._name | split: '_' %} Median minutes for {{ words[-1] | capitalize }}"
    sql: median(${event_duration_in_minutes});;
    drill_fields: [detail*]
    description: "{% assign words = _view._name | split: '_' %} Median minutes between ticket {{ words[-1] }} started & {{ words[-1] }} ended"
    value_format_name: duration_minutes
  }

  measure: avg_minutes_to_action {
    type: average
    group_label: "Action Time Metrics"
    label: "Average minutes to Action"
    sql: ${action_time_in_minutes};;
    drill_fields: [detail*]
    description: "{% assign words = _view._name | split: '_' %} Average minutes between ticket {{ words[-1] }} started & first action occurred ({{ words[-1] }} ended OR agent response)
    Calculates the time duration between:
    A) Moment an agent is assigned or the ticket status changes
    B) Until the agent response, ticket's status is changed or ticket is reassigned"
    # filters: [event_category: "handling"]
    value_format_name: duration_minutes
  }

  measure: median_minutes_to_action {
    type: number # had to make this a number due to symmetric aggregate issues
    group_label: "Action Time Metrics"
    label: "Median minutes to Action"
    sql: median(${action_time_in_minutes});;
    drill_fields: [detail*]
    description: "{% assign words = _view._name | split: '_' %} Median minutes between ticket {{ words[-1] }} started & first action occurred ({{ words[-1] }} ended OR agent response)"
    value_format_name: duration_minutes
  }

  measure: pct_new_tickets_breach_frt_higher_2m {
    type: number
    label: "% New Tickets Breach FRT in Chats Over New+Reopens (More than 2m) "
    group_label: "CX measures"
    value_format_name: percent_2
    sql: ${count_new_tickets_rt_breach_higher_2m}/nullif(${count_cx_volume},0);;
    drill_fields: [cx_response_detail*]
    description: "Percentage of new tickets where response time for CX Interaction is higher than 2 minutes"
  }

  measure: pct_new_tickets_breach_frt_higher_8hs {
    type: number
    label: "% New Tickets Breach FRT in Emails Over New+Reopens (More than 8hs) "
    group_label: "CX measures"
    value_format_name: percent_2
    sql: ${count_new_tickets_rt_breach_higher_8hs}/nullif(${count_cx_volume},0);;
    drill_fields: [cx_response_detail*]
    description: "Percentage of new tickets where response time for CX Interaction is higher than 8 hours over total volume"
  }

  measure: count_distinct_event_dates {
    type: count_distinct
    label: "Count Distinct Event Start Dates"
    group_label: "CX measures"
    sql: ${event_started_at_date} ;;
    drill_fields: [cx_response_detail*]
    description: "Count distinct dates for the cases filtered"
  }

 #measure: count_distinct_agents {
 #  label: "Count Distinct Agents"
 #  type: count_distinct
 #  sql: ${author_user_id} ;;
 #  filters: {
 #    field: author_role
 #    value: "agent"
 #  }
 #  drill_fields: [tickets.ticket_detail*]
 #  description: "Count distinct cases where user role is agent"
 #}

  measure: count_distinct_assigned_agents {
    label: "Count Distinct Assigned Agents"
    type: count_distinct
    sql: ${event_assigned_agent_id} ;;
    drill_fields: [detail2*]
    description: "Count distinct assigned agents"
  }

  dimension: is_updated_following_7_days {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${event_started_at_raw} is not null
            and ${event_started_at_raw} between date_trunc('day', {% parameter date_selector %})
            and date_trunc('day', {% parameter date_selector %}) + interval '7 day'
            then 'true'
            else 'false'
          end;;
    description: "Custom Filter to capture tickets that were updated in the following 7 days of the 'updated' date selected"
  }

  dimension: is_updated_last_14_days {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${event_started_at_raw} is not null
            and ${event_started_at_raw} between date_trunc('day', {% parameter date_selector %}) - interval '13 day'
            and date_trunc('day', {% parameter date_selector %}) + interval '1 day'  then 'true'
            else 'false'
          end;;
    description: "Custom Filter to capture tickets that were updated in the following 14 days of the 'updated' date selected"
  }

  dimension: is_updated_last_7_weeks {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${event_started_at_raw} is not null
            and ${event_started_at_raw} between date_trunc('week', {% parameter date_selector %}) - interval '6 week'
            and date_trunc('week', {% parameter date_selector %}) + interval '1 week'  then 'true'
            else 'false'
          end;;
    description: "Custom Filter to capture tickets that were updated in the last 7 weeks of the 'updated' date selected"
  }

  dimension: is_updated_last_7_days {
    type: yesno
    group_label: "CX report filters"
    sql: case
            when ${event_started_at_raw} is not null
              and ${event_started_at_raw} between date_trunc('day', {% parameter date_selector %}) - interval '6 day'
              and date_trunc('day', {% parameter date_selector %}) + interval '1 day'  then 'true'
              else 'false'
            end;;
    description: "Custom Filter to capture tickets that were updated in the last 7 days of the 'updated' date selected"
  }


  dimension: is_cx_updated_last_7_days {
    type: yesno
    group_label: "CX report filters"
    sql: case
            when ${event_started_at_raw} is not null and ${is_cx_volume} = true
              and ${event_started_at_raw} between date_trunc('day', {% parameter date_selector %}) - interval '6 day'
              and date_trunc('day', {% parameter date_selector %}) + interval '1 day'  then 'true'
              else 'false'
            end;;
    description: "Custom Filter to capture tickets that are considered CX volume in the last 7 days of the 'updated' date selected"
  }

  dimension: is_cx_updated_following_7_days {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${event_started_at_raw} is not null and ${is_cx_volume} = true
            and ${event_started_at_raw} between date_trunc('day', {% parameter date_selector %})
            and date_trunc('day', {% parameter date_selector %}) + interval '7 day'
            then 'true'
            else 'false'
          end;;
    description: "Custom Filter to capture tickets that are considered CX volume in the following 7 days of the 'updated' date selected"
  }

  dimension: is_cx_updated_last_14_days {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${event_started_at_raw} is not null and ${is_cx_volume} = true
            and ${event_started_at_raw} between date_trunc('day', {% parameter date_selector %}) - interval '13 day'
            and date_trunc('day', {% parameter date_selector %}) + interval '1 day'  then 'true'
            else 'false'
          end;;
    description: "Custom Filter to capture tickets that are considered CX volume in the last 14 days of the 'updated' date selected"
  }

  dimension: is_cx_updated_last_7_weeks {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${event_started_at_raw} is not null and ${is_cx_volume} = true
            and ${event_started_at_raw} between date_trunc('week', {% parameter date_selector %}) - interval '6 week'
            and date_trunc('week', {% parameter date_selector %}) + interval '1 week'  then 'true'
            else 'false'
          end;;
    description: "Custom Filter to capture tickets that are considered CX volume in the last 7 weeks of the 'updated' date selected"
  }

#}

}
