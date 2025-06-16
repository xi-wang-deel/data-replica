view: zendesk_support_deel__events_history {
  sql_table_name:
   -- if dev -- dev_analytics.zendesk.zendesk_support_deel__events_history
   -- if prod -- analytics.zendesk.zendesk_support_deel__events_history
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH_WEBB' ;;
## Created date:05/10/24;;
## Updated date:17/10/24;;
## Description:'

      # This model surfaces only the relevant field changes and creates the concept of 'events'; an event is something significant that happens on a ticket. So far, we have created the following events
      # - assign: when the assignee on the ticket changes. THe event starts and ends with an assignee change and the duration of the event indicates how long the ticket was assigned to an agent for.
      # - status: when the status on the ticket changes. The event starts and ends with a status change and the duration of the event indicates how long the ticket was in a particular status for.
      # - handling: this is custom event and can start and end with either a status change or an assignee change. A 'handling' is considered to be the period of time that a ticket is being actively handled by an agent, therefore not all status changes are included in the handling events. For example, tickets that move from 'hold' to 'open' are not considered a handling event, as during this time the ticket was in a 'waiting' status so was not being actively handled by an agent.

      # More event categories may be added later on.';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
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
      is_cx_productivity,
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

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: event_history_unique_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.event_history_unique_id ;;
    description: "Unique Identifier of the model. Created from ticket_id, event_category, event_started_at"
  }

  dimension: ticket_id {
    type: number
    sql: ${TABLE}.ticket_id ;;
    description: "Primary key. Automatically assigned when the ticket is created"
  }

  dimension: root_ticket_id {
    type: number
    sql: ${TABLE}.root_ticket_id ;;
    description: "Root ticket of this ticket"
  }

  dimension: author_user_id {
    hidden: yes
    type: number
    sql: ${TABLE}.author_user_id ;;
    description: "Unique identifier of the user that triggered the change"
  }

  dimension: event_assigned_agent_id {
    hidden: yes
    type: string
    sql: ${TABLE}.event_assigned_agent_id ;;
    description: "Unique Identifier of the ZD agent assigned to the ticket at the event starting time."
  }

  dimension: event_assigned_group_id {
    hidden: yes
    type: string
    sql: ${TABLE}.event_assigned_group_id ;;
    description: "Unique Identifier of the group assigned to the ticket at the event starting time."
  }

  dimension: tickets_field_history_unique_id {
    hidden: yes
    type: string
    sql: ${TABLE}.tickets_field_history_unique_id ;; # need to update this to tickets_field_history_unique_id when I've added it in DBT
    description: "Unique Identifier of the field change that triggered this event"
  }

  dimension: event_category {
    type: string
    sql: ${TABLE}.event_category ;;
    description: "Type of event being tracked; one of 'status', 'assign', 'handling'"
    }

  dimension: event_starting_name {
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Start"
    type: string
    sql: ${TABLE}.event_starting_name ;;
    description: "Name of the event that is being tracked; one of 'status', 'assign'. In most cases this is the same as 'event category', however for handling events, this field indicates the type of event update (status or assignee)"
  }

  dimension: event_starting_value_name {
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Start"
    label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Starting Value"
    type: string
    sql: ${TABLE}.event_starting_value_name ;;
    description: "Readable value of the event update; this is either the name of the new assignee or the new status of the ticket, depending on the category of the event."
  }

  dimension: event_starting_value_raw {
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Start"
    label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Raw Starting Value"
    type: string
    sql: ${TABLE}.event_starting_value_raw ;;
    description: "Raw value of the event update; for ticket movements this is the original ticket. For other events, it is the ID of the assignee/group or the uncleaned status."
    link: {
      url: "{% if event_category._value == 'escalation' or event_category._value == 'deescalation' or event_category._value == 'transfer' %}
              {% if event_starting_value_raw._value contains '-' %}
                https://letsdeel.atlassian.net/browse/{{ event_starting_value_raw._value }}
              {% else %}
                https://letsdeel.zendesk.com/agent/tickets/{{ event_starting_value_raw._value }}
              {% endif %}
            {% endif %}"
      label: "View Ticket"
    }
  }

  dimension: event_ending_name {
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} End"
    type: string
    sql: ${TABLE}.event_ending_name ;;
    description: "Name of the following event; one of 'status', 'assign'. In most cases this is the same as the 'event category', however for handling events, this field indicates the type of update on the following event (status or assignee)"
  }

  dimension: event_ending_value_name {
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} End"
    label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Ending Value"
    type: string
    sql: ${TABLE}.event_ending_value_name ;;
    description: "Readable value of the following event's update; this is either the name of the following assignee or the following status of the ticket, depending on the category of the event."
  }

  dimension: event_ending_value_raw {
    # hidden: yes
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} End"
    label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Raw Ending Value"
    type: string
    sql: ${TABLE}.event_ending_value_raw ;;
    description: "Raw value of the event update; for ticket movements this is the moved to ticket. For other events, it is the ID of the assignee/group or the uncleaned status."
    link: {
      url:
        "{% if event_category._value == 'escalation' or event_category._value == 'deescalation' or event_category._value == 'transfer' %}
          {% if event_ending_value_raw._value contains '-' %}
            https://letsdeel.atlassian.net/browse/{{ event_ending_value_raw._value }}
          {% else %}
            https://letsdeel.zendesk.com/agent/tickets/{{ event_ending_value_raw._value }}
          {% endif %}
        {% endif %}"
      label: "View Ticket"
    }
  }

  dimension: author_name {
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Author"
    label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Author Name"
    type: string
    sql: ${TABLE}.author_name ;;
    description: "Name of the user that has triggered the update. Linked by 'user id'"
  }

  dimension: author_role {
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Author"
    label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Author Role"
    type: string
    sql: ${TABLE}.author_role ;;
    description: "Role of the user that has triggered the update. Linked by user id"
  }

  dimension: event_assigned_group {
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Group"
    label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Group"
    type: string
    sql: ${TABLE}.event_assigned_group ;;
    description: "Name of the group assigned to the ticket at the time the event started"
  }

  dimension: event_assigned_group_category {
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Group"
    label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Group Category"
    type: string
    sql: ${TABLE}.event_assigned_group_category ;;
    description: "Category of the group assigned to the ticket at the time the event started"
  }

  dimension: event_ticket_status {
    label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Ticket Status"
    type: string
    sql: ${TABLE}.event_status ;;
    description: "Status of the ticket at the time the event started"
  }

  dimension: event_subcategory {
    label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Subcategory"
    type: string
    sql: ${TABLE}.event_subcategory ;;
    description: "A more detailed breakdown of the event category which highlights the 'initial' event, the 'last' event, and other general updates."
  }

  dimension: event_category_activity_rank {
    label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Activity Rank Asc"
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Activity Order"
    type: number
    sql: ${TABLE}.event_category_activity_rank_asc ;;
    description: "Indicates the position of this event activity in ascending order from the starting event to the ending event"
  }

  dimension: event_duration_in_seconds {
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Duration"
    group_item_label: "Seconds"
    type: number
    sql: ${TABLE}.event_duration_in_seconds ;;
    description: "Number of seconds between 'event started at' and 'event ended at'"
    }

    dimension: response_time_in_seconds {
      group_label: "Response Time"
      group_item_label: "Seconds"
      type: number
      sql: ${TABLE}.response_time_in_seconds ;;
      description: "Number of seconds between 'event started at' and 'response at'"
    }

    dimension: is_event_category_first_activity {
      label: "{% assign words = _view._name | split: '_' %} Is {{ words[-1] | capitalize }} First Activity?"
      group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Activity Order"
      type: yesno
      sql: ${TABLE}.is_event_category_first_activity ;;
      description: "Boolean to indicate whether this is the first activity in this event category on the ticket."
  }

  dimension: is_event_category_last_activity {
    label: "{% assign words = _view._name | split: '_' %} Is {{ words[-1] | capitalize }} Last Activity?"
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Activity Order"
    type: yesno
    sql: ${TABLE}.is_event_category_last_activity ;;
    description: "Boolean to indicate whether this is the last activity in this event category on the ticket."
  }

  dimension: is_agent_ooo {
    type: yesno
    sql: ${TABLE}.is_agent_ooo ;;
    description: "Boolean to indicate whether the 'agent ooo' tag was added to the ticket at the time of the event"
  }

  dimension: is_automation_author {
    type: yesno
    sql: ${TABLE}.is_automation_author ;;
    description: "Boolean to indicate if the field change was updated by a user that is flagged as an 'automation user'"
  }

  dimension: is_cx_volume {
    type: yesno
    sql: ${TABLE}.is_cx_volume ;;
    description: "Indicates if a 'reopening' of a ticket should be counted in cx volume metrics. For L1 and L2 Support groups, this is true in the following cases:
    - when the ticket is first_opened
    - reopenings from 'solved' by admin/agent where the user is not JIRA (specified IDs are JIRA users)
    - reopenings by end-user or when no user is recorded AND end user left a comment after the reopening
    - reopenings by Jira automations/users
    Other cases will default to 'false'"
    group_label: "CX dimensions"
  }

  dimension: is_cx_productivity {
    type: yesno
    sql: ${TABLE}.is_cx_productivity ;;
    description: "Indicates if the status change should be counted as an action for the agent.
      ticket moved from open/new to pending
      ticket moved from open/new to on hold
      ticket moved from open/new to on solved
      ticket moved from on hold to on hold"
    group_label: "CX dimensions"
  }

  dimension: cx_productivity_type {
    type: string
    sql: ${TABLE}.cx_productivity_type ;;
    description: "Type of CX productivity. Indicates ticket status from and to."
    group_label: "CX dimensions"
  }

  dimension: cx_volume_type {
    hidden: yes
    type: yesno
    sql: ${TABLE}.cx_volume_type ;;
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

  dimension_group: event_started_at {
    label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Started At"
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Start"
    type: time
    timeframes: [
      raw,
      time,
      hour_of_day,
      date,
      week,
      month
    ]
    sql: ${TABLE}.event_started_at ;;
    description: "Timestamp of the event starting ie. when the field change was made"
  }

  dimension_group: event_ended_at {
    label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} Ended At"
    group_label: "{% assign words = _view._name | split: '_' %} {{ words[-1] | capitalize }} End"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.event_ended_at ;;
    description: "Timestamp of the event ending ie. when the following field change was made"
  }

  dimension_group: response_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.response_at ;;
    description: "Timestamp of the first response to the ticket (ie. a comment was left) after the event started"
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
