include: "/looker/views/dbt_zendesk/base/tickets_field_history.view.lkml"

view: +tickets_field_history {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/21;;
## Updated date:12/14/24;;
## Description:' 'Tickets Field History Extended;;

#}

##################
#------SETS------#
##################

#{
  set: cx_response_detail {
    fields: [
      tickets.ticket_link,
      updated_time,
      assigned_agent_id,
      assigned_agent,
      cx_ticket_status,
      was_reopened,
      reopened_by,
      time_to_assignment_in_seconds_minutes,
      time_between_assignment_and_response_in_seconds_minutes,
      time_to_response_in_seconds_minutes
    ]
  }

  set: volume_detail {
    fields: [tickets.ticket_link, cx_ticket_status, assigned_agent_id, assigned_agent, assigned_agent_team_lead, assigned_agent_pod, reopened_by, updated_raw ]
  }

  measure: open_detail {
    drill_fields: [tickets.ticket_link,assigned_agent, value, days_since_ticket_created, tickets.created_date, updated_date]
    hidden:yes
    sql: 1=1 ;;
  }


#}



##################
#---PARAMETERS---#
##################

#{
  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_ticket_updated {
    group_label: "CX dimensions"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${updated_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${updated_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${updated_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${updated_quarter})
    END ;;
    description: "Dynamic timeframe allowing date agregation in filters - updated_at."
  }

  dimension: dynamic_timeframe_sla_breached_at {
    group_label: "SLAs"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${sla_breached_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${sla_breached_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${sla_breached_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${sla_breached_at_quarter})
    END ;;
    description: "Dynamic timeframe allowing date agregation in filters - breached_at."
  }

  parameter: date_selector {
    type: date_time
    description: "Use this field to select a date to filter results by."
  }

#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: is_updated_following_7_days {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${updated_raw} is not null
            and ${updated_raw} between date_trunc('day', {% parameter date_selector %})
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
          when ${updated_raw} is not null
            and ${updated_raw} between date_trunc('day', {% parameter date_selector %}) - interval '13 day'
            and date_trunc('day', {% parameter date_selector %}) + interval '1 day'  then 'true'
            else 'false'
          end;;
    description: "Custom Filter to capture tickets that were updated in the following 14 days of the 'updated' date selected"
  }

  dimension: is_updated_last_7_weeks {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${updated_raw} is not null
            and ${updated_raw} between date_trunc('week', {% parameter date_selector %}) - interval '6 week'
            and date_trunc('week', {% parameter date_selector %}) + interval '1 week'  then 'true'
            else 'false'
          end;;
    description: "Custom Filter to capture tickets that were updated in the last 7 weeks of the 'updated' date selected"
  }

  dimension: is_updated_last_7_days {
    type: yesno
    group_label: "CX report filters"
    sql: case
            when ${updated_raw} is not null
              and ${updated_raw} between date_trunc('day', {% parameter date_selector %}) - interval '6 day'
              and date_trunc('day', {% parameter date_selector %}) + interval '1 day'  then 'true'
              else 'false'
            end;;
    description: "Custom Filter to capture tickets that were updated in the last 7 days of the 'updated' date selected"
  }


  dimension: is_cx_updated_last_7_days {
    type: yesno
    group_label: "CX report filters"
    sql: case
            when ${cx_volume_updated_raw} is not null
              and ${cx_volume_updated_raw} between date_trunc('day', {% parameter date_selector %}) - interval '6 day'
              and date_trunc('day', {% parameter date_selector %}) + interval '1 day'  then 'true'
              else 'false'
            end;;
    description: "Custom Filter to capture tickets that are considered CX volume in the last 7 days of the 'updated' date selected"
  }

  dimension: is_cx_updated_following_7_days {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${cx_volume_updated_raw} is not null
            and ${cx_volume_updated_raw} between date_trunc('day', {% parameter date_selector %})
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
          when ${cx_volume_updated_raw} is not null
            and ${cx_volume_updated_raw} between date_trunc('day', {% parameter date_selector %}) - interval '13 day'
            and date_trunc('day', {% parameter date_selector %}) + interval '1 day'  then 'true'
            else 'false'
          end;;
    description: "Custom Filter to capture tickets that are considered CX volume in the last 14 days of the 'updated' date selected"
  }

  dimension: is_cx_updated_last_7_weeks {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${cx_volume_updated_raw} is not null
            and ${cx_volume_updated_raw} between date_trunc('week', {% parameter date_selector %}) - interval '6 week'
            and date_trunc('week', {% parameter date_selector %}) + interval '1 week'  then 'true'
            else 'false'
          end;;
    description: "Custom Filter to capture tickets that are considered CX volume in the last 7 weeks of the 'updated' date selected"
  }

  dimension: is_cx_volume_rt_higher_2m {
    hidden: yes
    type: yesno
    sql: ${cx_ticket_status} is not null and (${TABLE}.time_to_response_seconds/60>2)  ;;
  }

  dimension: is_cx_volume_rt_higher_8hs {
    hidden: yes
    type: yesno
    sql: ${cx_ticket_status} is not null and (${TABLE}.time_to_response_seconds/60>480)  ;;
  }

  dimension: is_cx_volume_new_tickets_rt_higher_2m {
    group_label: "CX Breach"
    type: yesno
    sql: ${is_cx_volume_new_tickets} = 'Yes' and (${TABLE}.time_to_response_seconds/60>2)  ;;
    description: "True if response time for CX Interaction is higher than 2 minutes"
  }

  dimension: is_cx_volume_new_tickets_rt_higher_8hs {
    group_label: "CX Breach"
    type: yesno
    sql: ${is_cx_volume_new_tickets} = 'Yes' and (${TABLE}.time_to_response_seconds/60>480)  ;;
    description: "True if response time for CX Interaction is higher than 8 hours"
  }

  dimension: is_cx_volume_reopened_tickets_rt_higher_24hs {
    group_label: "CX Breach"
    type: yesno
    sql: ${is_cx_volume_reopened_tickets} = 'Yes' and (${TABLE}.time_to_response_seconds/60>1440)  ;;
    description: "True if response time for a reopened CX Interaction is higher than 24 hours"
  }

  dimension: is_cx_volume {
    group_label: "CX Breach"
    type: yesno
    sql: ${cx_ticket_status} is not null  ;;
    description: "True if ticket is considered as CX Interaction"
  }

  dimension: is_cx_volume_new_tickets {
    group_label: "CX Breach"
    type: yesno
    sql: ${cx_ticket_status} = 'new'  ;;
    description: "True if ticket is considered 'new' as CX Interaction"
  }

  dimension: is_cx_volume_reopened_tickets {
    group_label: "CX Breach"
    type: yesno
    sql: ${cx_ticket_status} = 'reopened'  ;;
    description: "True if ticket is considered 'reopened' as CX Interaction"
  }

  dimension: is_ticket_last_daily_status {
    type: yesno
    sql: ${TABLE}.is_last_daily_status = 'Yes'  ;;
    description: "True if ticket status update is the last of the day"
  }

  dimension: internal_help_request_type_assistance {
    type: yesno
    sql: case when ${TABLE}.internal_help_request_type = 'assistance_request' then true end ;;
    description: "True if the Category for the internal help request = 'assistance_request'"
  }


  dimension: time_to_assignment_in_seconds_minutes {
    type: number
    hidden: yes
    sql: case
            when (${TABLE}.waiting_time_seconds <=0) then 0
            else ${time_to_response_in_seconds_minutes} - ${waiting_time_in_seconds_minutes}
          end;;
  }

  dimension: time_between_assignment_and_response_in_seconds_minutes {
    type: number
    hidden: yes
    sql:${time_to_response_in_seconds_minutes} - ${time_to_assignment_in_seconds_minutes}
      ;;
  }

  dimension: minutes_between_assignment_and_status_change {
    type: number
    sql:iff(${TABLE}.time_from_assignment_to_status_change_seconds <=0, 0 , ${TABLE}.time_from_assignment_to_status_change_seconds) / 60.0
      ;;
    description: "Time between assignment and status change (minutes)"
  }

  dimension: time_between_assignment_and_status_change_in_seconds_minutes {
    type: number
    value_format: "[hh]:mm:ss"
    sql:iff(${TABLE}.time_from_assignment_to_status_change_seconds <=0, 0 , ${TABLE}.time_from_assignment_to_status_change_seconds) / 86400.0
      ;;
    description: "Time between assignment and status change (hh:mm:ss)"
  }

  dimension: waiting_time_in_seconds_minutes {
    type: number
    hidden: yes
    value_format: "[hh]:mm:ss"
    sql: case when (${TABLE}.waiting_time_seconds / 86400.0 >= 0)
          then (${TABLE}.waiting_time_seconds / 86400.0)
          else 0
          end;;
    description: "Waiting Time: time between assignment and response/status change (hh:mm:ss)"
  }

  dimension: waiting_time_in_minutes {
    type: number
    value_format_name: decimal_2
    sql: case when (${TABLE}.waiting_time_seconds / 60 >= 0)
          then (${TABLE}.waiting_time_seconds / 60)
          else 0
          end;;
    description: "Waiting Time: time between assignment and response/status change (minutes)"
  }



  dimension_group: agent_cohort_week_number {
    type: duration
    intervals: [week]
    sql_start: ${agent_cohort_starting_flag_raw};;
    sql_end: ${updated_raw};;
    description: "The week age between the Agent finished Oboarding and the tickets creation"
  }

  dimension: assigned_agent_cohort_flag_created {
    type: yesno
    sql:  case
              when ${TABLE}.agent_cohort_starting_flag < ${tickets.created_raw}  then true
              else false
          end;;
    description: "Custom Filter to capture tickets handled by agent once the cohort training period ends. True if Cohort starting date for the agent is greather than the ticket created date"
  }
  dimension: assigned_agent_cohort_flag_solved {
    type: yesno
    sql:  case
              when ${TABLE}.agent_cohort_starting_flag < ${tickets_history_fact.solved_raw}  then true
              else false
          end;;
  }
  dimension: assigned_agent_cohort_flag_closed {
    type: yesno
    sql:  case
              when ${TABLE}.agent_cohort_starting_flag < ${tickets_history_fact.closed_raw}  then true
              else false
          end;;
    description: "Custom Filter to capture tickets handled by agent once the cohort training period ends. True if Cohort starting date for the agent requesting internal help is greather than the ticket closed date"
  }

  dimension: cx_volume_status {
    type: string
    sql:  case
              when ${TABLE}.new_status = 'new' then 'New'
              when ${TABLE}.new_status = 'reopened' and ${TABLE}.reopened_by = 'end_user' then 'Reopened - end_user'
              when ${TABLE}.new_status = 'reopened' and ${TABLE}.reopened_by = 'agent' then 'Reopened - agent'
              when ${TABLE}.new_status = 'reopened' and ${TABLE}.reopened_by = 'jira' then 'Reopened - jira'
              when ${TABLE}.new_status = 'reopened' and ${TABLE}.reopened_by = 'long_on_hold' then 'Reopened - long_on_hold'
          end;;
    description: "Custom Logic to consider a ticket interaction in CX volumne only when is new or reopened. Other statuses combinations are not taken into account - Owner: Yoav Le Ran"

  }

  dimension: time_to_response_in_seconds_minutes {
    type: number
    hidden: yes
    value_format: "[hh]:mm:ss"
    sql: ${TABLE}.time_to_response_seconds / 86400.0 ;;
    description: "Time to respond (hh:mm:ss)"
  }

  dimension: time_to_response_in_minutes {
    type: number
    sql: ${TABLE}.time_to_response_seconds / 60 ;;
    description: "Time to respond in minutes"
  }


  dimension: time_handling_in_seconds_minutes {
    type: number
    hidden: yes
    value_format: "[hh]:mm:ss"
    sql: ${TABLE}.time_handling / 86400.0 ;;
    description: "Time between statuses (hh:mm:ss)"
  }

  dimension: time_handling_in_minutes{
    type: number
    value_format: "0.00"
    sql: 1.00 * TIMESTAMPDIFF(minute, ${updated_raw}, ${following_status_update_raw}) ;;
    description: "Minutes between statuses"
  }

  dimension_group: cx_volume_updated {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      hour_of_day,
      time_of_day,
      day_of_week,
      day_of_month,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: case when ${cx_ticket_status} = 'new' then ${TABLE}.created_at
              when ${cx_ticket_status} = 'reopened' then ${TABLE}.updated
         end;;
    description: "Custom Logic to consider a ticket interaction in CX volumne as handled only when is new or reopened. Other statuses combinations are not taken into account - Owner: Yoav Le Ran"
  }

#}

##################
#---MEASURES. ---#
##################

#{
  measure: count {
    type: count
    drill_fields: [volume_detail*]
    link: {label: "Status/Days Open Detail"  url: "{{ open_detail._link }}&sorts=tickets_field_history.days_since_ticket_created+desc"}
    description: "Count total cases"
  }

  measure: average {
    type: average
    drill_fields: [volume_detail*]
    description: "Count Average of total cases"
  }

  measure: count_new_tickets {
    label: "New Tickets Count"
    type: count_distinct
    sql: case when ${field_name} = 'status' and ${value} = 'new' then ${ticket_id} end;;
    drill_fields: [volume_detail*]
    description: "Count tickets updated to status 'new'"
  }

  measure: count_reopened_tickets {
    label: "Distinct Tickets Count Reopened"
    type: count_distinct
    sql: case when ${was_reopened} = true then ${ticket_id} end;;
    drill_fields: [volume_detail*]
    description: "Count tickets considered in CX custom interaction logic as status 'reopened' - Owner: Yoav Le Ran"
  }

  measure: count_distinct_tickets {
    label: "Distinct Tickets Count "
    type: count_distinct
    sql: ${ticket_id} ;;
    drill_fields: [volume_detail*]
    description: "Count distinct cases"
  }

  measure: percent_reopened_tickets {
    label: "Distinct Tickets % Reopened"
    type: number
    value_format_name: percent_2
    sql: ${count_reopened_tickets}/ nullif(${count_distinct_tickets},0) ;;
    drill_fields: [volume_detail*]
    html:

    Count Reopened: {{count_reopened_tickets._rendered_value}} <br>
    Count Total: {{count_distinct_tickets._rendered_value}}<br>
    <br>
    {{count_new_tickets._rendered_value}} New Tickets;;
    description: "Percentage of tickets considered in CX custom interaction logic as status 'reopened' - Owner: Yoav Le Ran"
  }


  measure: count_distinct_agents {
    label: "Count Distinct Agents"
    type: count_distinct
    sql: case when ${user_is_agent} = 'Yes' then ${user_id} end ;;
    filters: {
      field: user_is_agent
      value: "yes"
    }
    drill_fields: [tickets.ticket_detail*]
    description: "Count distinct cases where user role is agent"
  }

  measure: count_distinct_assigned_agents {
    label: "Count Distinct Assigned Agents"
    type: count_distinct
    sql: ${assigned_agent} ;;
    drill_fields: [ticket_id ,assigned_agent]
    description: "Count distinct assigned agents"
  }

  measure: count_requested_internal_help_tickets {
    label: "Count Internal Help Requested Tickets (any Type) "
    type: count_distinct
    sql: case when ${assigned_agent_requested_internal_help} = true then ${ticket_id} end;;
    filters: {
      field: assigned_agent_requested_internal_help
      value: "yes"
    }
    drill_fields: [volume_detail*]
    description: "Count Internal Help Requested Tickets (indicated by 'internal_help' tags added at specfic times"
    hidden: yes
  }

  measure: count_requested_internal_help_assistance_tickets {
    label: "Count Internal Help Assistance Requested Tickets "
    type: count_distinct
    sql: case when ${internal_help_request_type_assistance} = true then ${ticket_id} end;;
    filters: {
      field: internal_help_request_type_assistance
      value: "yes"
    }
    drill_fields: [tickets.ticket_link, cx_ticket_status, assigned_agent, internal_help_request_type, updated_raw]
    description: "Count Internal tickets where Help Requested was of type 'assistance_request'"
  }

  measure: agent_assistance_rate {
    type: number
    label: "Assistance Rate % "
    value_format: "0.00\%"
    sql: ${count_requested_internal_help_assistance_tickets}/nullif(${count_distinct_tickets},0) * 100;;
    drill_fields: [count_requested_internal_help_assistance_tickets, count_distinct_tickets]
    description: "Internal Assistance help tickets an agent raises compared to the amount of tickets they handle"
  }

  measure: agent_help_requested_rate {
    type: number
    label: "Help Requested Rate % "
    value_format: "0.00\%"
    sql: ${count_requested_internal_help_tickets}/nullif(${count_distinct_tickets},0) * 100;;
    drill_fields: [count_requested_internal_help_assistance_tickets, count_distinct_tickets]
    description: "Internal help tickets (any Type) an agent raises compared to the amount of tickets they handle"
  }


  measure: max_updated_time {
    type: date
    sql: MAX(${updated_raw}) ;;
    convert_tz: no
    description: "Ticket Maximum Updated Time"
  }

  measure: avg_handle_time {
    type: average
    group_label: "Handling Time (Time between status changes)"
    filters:[is_cx_volume: "Yes"]
    sql: ${time_handling_in_minutes} ;;
    value_format_name: decimal_2
    drill_fields: [volume_detail*, avg_handle_time]
    description: "Average Time between status changes"
  }

  measure: median_handle_time {
    type: median
    group_label: "Handling Time (Time between status changes)"
    filters:[is_cx_volume: "Yes"]
    sql: ${time_handling_in_minutes} ;;
    value_format_name: decimal_2
    drill_fields: [volume_detail*, avg_handle_time]
    description: "Median Time between status changes"
  }

  measure: avg_time_between_assignment_and_status_change_in_seconds_minutes {
    type: average
    label: "Average time between assignment & status change"
    group_label: "Time between assignment & status change"
    filters:[is_cx_volume: "Yes"]
    sql: ${time_between_assignment_and_status_change_in_seconds_minutes};;
    value_format: "[hh]:mm:ss"
    drill_fields: [volume_detail*, time_between_assignment_and_status_change_in_seconds_minutes]
    description: "Average time between assignment & status change (hh:mm:ss)"
  }

  measure: median_time_between_assignment_and_status_change_in_seconds_minutes {
    type: median
    label: "Median(p50) time between assignment & status change"
    group_label: "Time between assignment & status change"
    filters:[is_cx_volume: "Yes"]
    sql: ${time_between_assignment_and_status_change_in_seconds_minutes};;
    value_format: "[hh]:mm:ss"
    drill_fields: [volume_detail*, time_between_assignment_and_status_change_in_seconds_minutes]
    description: "Median time between assignment & status change (hh:mm:ss)"
  }

  measure: p95_time_between_assignment_and_status_change_in_seconds_minutes {
    type: percentile
    percentile: 95
    label: "p95 time between assignment & status change"
    group_label: "Time between assignment & status change"
    filters:[is_cx_volume: "Yes"]
    value_format: "[hh]:mm:ss"
    sql: ${time_between_assignment_and_status_change_in_seconds_minutes};;
    drill_fields: [volume_detail*, time_between_assignment_and_status_change_in_seconds_minutes]
    description: "95 percentile time between assignment & status change (hh:mm:ss)"
  }

  measure: avg_minutes_between_assignment_and_status_change {
    type: average
    label: "Average minutes between assignment & status change"
    group_label: "Time between assignment & status change"
    filters:[is_cx_volume: "Yes"]
    sql: ${minutes_between_assignment_and_status_change};;
    value_format_name: decimal_2
    drill_fields: [volume_detail*, minutes_between_assignment_and_status_change, time_between_assignment_and_status_change_in_seconds_minutes]
    description: "Average time between assignment & status change (minutes)"
  }

  measure: median_minutes_between_assignment_and_status_change {
    type: median
    label: "Median(p50) minutes between assignment & status change"
    group_label: "Time between assignment & status change"
    filters:[is_cx_volume: "Yes"]
    sql: ${minutes_between_assignment_and_status_change};;
    value_format_name: decimal_2
    drill_fields: [volume_detail*, minutes_between_assignment_and_status_change, time_between_assignment_and_status_change_in_seconds_minutes]
    description: "Median time between assignment & status change (minutes)"
  }

  measure: p95_minutes_between_assignment_and_status_change {
    type: percentile
    percentile: 95
    label: "p95 minutes between assignment & status change"
    group_label: "Time between assignment & status change"
    filters:[is_cx_volume: "Yes"]
    value_format_name: decimal_2
    sql: ${minutes_between_assignment_and_status_change};;
    drill_fields: [volume_detail*, minutes_between_assignment_and_status_change, time_between_assignment_and_status_change_in_seconds_minutes]
    description: "95 percentile time between assignment & status change (minutes)"
  }

  measure: count_distinct_dates {
    label: "Count Distinct Dates"
    type: count_distinct
    sql: ${updated_date} ;;
    drill_fields: [volume_detail*, updated_date ]
    description: "Count distinct dates for the cases filtered"
  }

  measure: avg_response_time {
    type: average
    filters:[is_cx_volume: "Yes"]
    sql: ${time_to_response_in_minutes} ;;
    value_format_name: decimal_2
    drill_fields: [volume_detail*, avg_response_time]
    description: "Average time to respond"
  }

  measure: median_response_time {
    type: median
    filters:[is_cx_volume: "Yes"]
    sql: ${time_to_response_in_minutes} ;;
    value_format_name: decimal_2
    drill_fields: [volume_detail*, median_response_time]
    description: "Median time to respond"
  }

  measure: median_minutes_seconds_to_response_time {
    type: median
    filters:[is_cx_volume: "Yes"]
    sql:${time_to_response_in_seconds_minutes};;
    value_format: "[hh]:mm:ss"
    drill_fields: [cx_response_detail*]
    description: "Median time to respond (hh:mm:ss)"
  }

  measure: avg_minutes_seconds_to_response_time {
    type: average
    filters:[is_cx_volume: "Yes"]
    sql: ${time_to_response_in_seconds_minutes} ;;
    value_format: "[hh]:mm:ss"
    drill_fields: [cx_response_detail*]
    description: "Average time to respond (hh:mm:ss)"
  }

  measure: avg_waiting_time {
    type: average
    filters:[is_cx_volume: "Yes"]
    sql: ${waiting_time_in_minutes} ;;
    value_format_name: decimal_2
    drill_fields: [volume_detail*, avg_waiting_time]
    description: "Average waiting time in minutes: time between assignment and response/status change"
  }

  measure: median_waiting_time {
    type: median
    filters:[is_cx_volume: "Yes"]
    sql: ${waiting_time_in_minutes} ;;
    value_format_name: decimal_2
    drill_fields: [volume_detail*, median_waiting_time]
    description: "Median waiting time in minutes: time between assignment and response/status change"
  }

  measure: median_minutes_seconds_waiting_time {
    type: median
    filters:[is_cx_volume: "Yes"]
    sql: ${waiting_time_in_seconds_minutes} ;;
    value_format: "[hh]:mm:ss"
    drill_fields: [volume_detail*, median_waiting_time]
    description: "Median waiting time: time between assignment and response/status change (hh:mm:ss)"
  }

  measure: avg_minutes_seconds_waiting_time {
    type: average
    filters:[is_cx_volume: "Yes"]
    sql: ${waiting_time_in_seconds_minutes} ;;
    value_format: "[hh]:mm:ss"
    drill_fields: [volume_detail*, median_waiting_time]
    description: "Average waiting time: time between assignment and response/status change (hh:mm:ss)"
  }


  measure: count_rt_breach_higher_2m {
    type: sum
    label: "Count Breach RT in Chats (More than 2m) "
    group_label: "CX Breach measures"
    filters:  [is_cx_volume_rt_higher_2m: "Yes"]
    sql:case when  ${is_cx_volume_rt_higher_2m} = 'Yes' then 1 end;;
    drill_fields: [cx_response_detail*]
    description: "Count tickets where response time for CX Interaction is higher than 2 minutes"
  }

  measure: count_rt_breach_higher_8hs {
    type: sum
    label: "Count Breach RT in Emails (More than 8hs) "
    group_label: "CX Breach measures"
    filters:  [is_cx_volume_rt_higher_8hs: "Yes"]
    sql:case when  ${is_cx_volume_rt_higher_8hs} = 'Yes' then 1 end;;
    drill_fields: [cx_response_detail*]
    description: "Count tickets where response time for CX Interaction is higher than 8 hours"
  }

  measure: count_new_tickets_rt_breach_higher_2m {
    type: sum
    label: "Count New Tickets Breach RT in Chats (More than 2m) "
    group_label: "CX Breach measures"
    filters:  [is_cx_volume_new_tickets_rt_higher_2m: "Yes"]
    sql:case when  ${is_cx_volume_new_tickets_rt_higher_2m} = 'Yes' then 1 end;;
    drill_fields: [cx_response_detail*]
    description: "Count new tickets where response time for CX Interaction is higher than 2 minutes"
  }

  measure: count_new_tickets_rt_breach_higher_8hs {
    type: sum
    label: "Count new Tickets Breach RT in Emails (More than 8hs) "
    group_label: "CX Breach measures"
    filters:  [is_cx_volume_new_tickets_rt_higher_8hs: "Yes"]
    sql:case when  ${is_cx_volume_new_tickets_rt_higher_8hs} = 'Yes' then 1 end;;
    drill_fields: [cx_response_detail*]
    description: "Count new tickets where response time for CX Interaction is higher than 8 hours"
  }

  measure: count_reopened_tickets_rt_breach_higher_24hs {
    type: sum
    label: "Count Reopened Tickets Breach RT in Emails (More than 24hs) "
    group_label: "CX Breach measures"
    filters:  [is_cx_volume_reopened_tickets_rt_higher_24hs: "Yes"]
    sql:case when  ${is_cx_volume_reopened_tickets_rt_higher_24hs} = 'Yes' then 1 end;;
    drill_fields: [cx_response_detail*]
    description: "Count reopened tickets where response time for CX Interaction is higher than 24 hours"
  }

  measure: count_cx_volume {
    type: sum
    group_label: "CX Breach measures"
    filters:  [is_cx_volume: "Yes"]
    sql:case when  ${is_cx_volume} = 'Yes' then 1 end;;
    drill_fields: [cx_response_detail*]
    description: "Count tickets considered as an CX Interaction (new or reopened)"
  }

  measure: count_cx_new_volume {
    type: sum
    group_label: "CX Breach measures"
    filters:  [is_cx_volume_new_tickets: "Yes"]
    sql:case when  ${is_cx_volume_new_tickets} = 'Yes' then 1 end;;
    drill_fields: [cx_response_detail*]
    description: "Count tickets considered as new in an CX Interaction"
  }

  measure: count_cx_reopened_volume {
    type: sum
    group_label: "CX Breach measures"
    filters:  [is_cx_volume_reopened_tickets: "Yes"]
    sql:case when  ${is_cx_volume_reopened_tickets} = 'Yes' then 1 end;;
    drill_fields: [cx_response_detail*]
    description: "Count tickets considered as reopened in an CX Interaction"
  }


  measure: pct_breach_higher_2m {
    type: number
    label: "% Breach RT in Chats (More than 2m) "
    group_label: "CX Breach measures"
    value_format: "0.00\%"
    sql: coalesce(${count_rt_breach_higher_2m}/nullif(${count_cx_volume},0),0) * 100;;
    drill_fields: [cx_response_detail*]
    description: "Percentage of tickets where response time for CX Interaction is higher than 2 minutes"
  }

  measure: pct_breach_frt_higher_8hs {
    type: number
    label: "% Breach RT in Emails (More than 8hs) "
    group_label: "CX Breach measures"
    value_format: "0.00\%"
    sql: coalesce(${count_rt_breach_higher_8hs}/nullif(${count_cx_volume},0),0) * 100;;
    drill_fields: [cx_response_detail*]
    description: "Percentage of tickets where response time for CX Interaction is higher than 8 hours"
  }

  measure: pct_new_tickets_breach_higher_2m {
    type: number
    label: "% New Tickets Breach FRT in Chats Over New+Reopens (More than 2m) "
    group_label: "CX Breach measures"
    value_format: "0.00\%"
    sql: coalesce(${count_new_tickets_rt_breach_higher_2m}/nullif(${count_cx_volume},0),0) * 100;;
    drill_fields: [cx_response_detail*]
    description: "Percentage of new tickets where response time for CX Interaction is higher than 2 minutes"
  }

  measure: pct_new_tickets_breach_frt_higher_8hs {
    type: number
    label: "% New Tickets Breach FRT in Emails Over New+Reopens (More than 8hs) "
    group_label: "CX Breach measures"
    value_format: "0.00\%"
    sql: coalesce(${count_new_tickets_rt_breach_higher_8hs}/nullif(${count_cx_volume},0),0) * 100;;
    drill_fields: [cx_response_detail*]
    description: "Percentage of new tickets where response time for CX Interaction is higher than 8 hours over total volume"
  }

  measure: pct_new_tickets_breach_frt_higher_8hs_over_new_volume {
    type: number
    label: "% New Tickets Breach FRT in Emails Over New (More than 8hs) "
    group_label: "CX Breach measures"
    value_format: "0.00\%"
    sql: coalesce(${count_new_tickets_rt_breach_higher_8hs}/nullif(${count_cx_new_volume},0),0) * 100;;
    drill_fields: [cx_response_detail*]
    description: "Percentage of new tickets where response time for CX Interaction is higher than 8 hours over only 'new' volume"
  }

  measure: pct_reopened_tickets_breach_frt_higher_24hs_over_reopened_volume {
    type: number
    label: "% Reopened Tickets Breach RT in Emails Over Reopened (More than 24hs) "
    group_label: "CX Breach measures"
    value_format: "0.00\%"
    sql: coalesce(${count_reopened_tickets_rt_breach_higher_24hs}/nullif(${count_cx_reopened_volume},0),0) * 100;;
    drill_fields: [cx_response_detail*]
    description: "Percentage of reopened tickets where response time for CX Interaction is higher than 24 hours over only 'reopened' volume"
  }

#}

}
