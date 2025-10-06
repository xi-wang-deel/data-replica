view: zendesk_support_deel__slas {
  sql_table_name:
   -- if dev -- dev_analytics.zendesk.zendesk_support_deel__slas
   -- if prod -- analytics.zendesk.zendesk_support_deel__slas
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH_WEBB' ;;
## Created date:06/04/25;;
## Updated date:06/04/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    group_label: "4 - IDs"
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key of the ke; formed from ticket_id, metric, instance_id"
  }

  dimension: ticket_id {
    group_label: "4 - IDs"
    type: number
    sql: ${TABLE}.ticket_id ;;
    description: "Primary key. Automatically assigned when the ticket is created"
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico" height=16 width=16> {{ value }}</a> ;;
  }

  dimension: instance_id {
    group_label: "4 - IDs"
    type: number
    sql: ${TABLE}.instance_id ;;
    description: "The instance of the metric associated with the event."
  }

  dimension: root_ticket_id {
    group_label: "4 - IDs"
    type: number
    sql: ${TABLE}.root_ticket_id ;;
    description: "Unique identifier of the ticket that started the movement chain"
  }

  dimension: sla_breach_assignee_id {
    group_label: "4 - IDs"
    type: string
    sql: ${TABLE}.sla_breach_assignee_id ;;
    description: "Unique ID of the ZD user who was assigned to the ticket at the time the SLA was breached"
  }

  dimension: metric_fulfilled_assignee_id {
    group_label: "4 - IDs"
    type: string
    sql: ${TABLE}.metric_fulfilled_assignee_id ;;
    description: "Unique ID of the ZD user who was assigned to the ticket at the time the SLA was fulfilled"
  }

  dimension: metric {
    group_label: "1 - Metric details"
    type: string
    sql: ${TABLE}.metric ;;
    description: "The instance of the metric associated with the event."
  }

  dimension: sla_name {
    group_label: "1 - SLA details"
    type: string
    sql: ${TABLE}.sla_name ;;
    description: "Name of the SLA policy applied on this metric on this ticket"
  }

  dimension: sla_breach_assignee_name {
    group_label: "3 - Breach"
    type: string
    sql: ${TABLE}.sla_breach_assignee_name ;;
    description: "Name of the ZD user who was assigned to the ticket at the time the SLA was breached"
  }

  dimension: metric_fulfilled_assignee_name {
    group_label: "3 - Fulfillment"
    type: string
    sql: ${TABLE}.metric_fulfilled_assignee_name ;;
    description: "Name of the ZD user who was assigned to the ticket at the time the SLA was fulfilled"
  }

  dimension: metric_source {
    group_label: "1 - Metric details"
    type: string
    sql: ${TABLE}.metric_source ;;
    description: "Source of the metric calculation. Options are; manual, sla_policy."
  }

  dimension: sla_source {
    group_label: "1 - SLA details"
    type: string
    sql: ${TABLE}.sla_source ;;
    description: "If there is an SLA target applied, then this is the source of this SLA. Options are; manual, sla_policy."
  }

  dimension: metric_granularity {
    group_label: "1 - Metric details"
    type: string
    sql: ${TABLE}.metric_granularity ;;
    description: "Whether this metric is measured on a 'ticket' or 'support_case' level"
  }

  dimension: sla_target_in_minutes {
    group_label: "1 - SLA details"
    type: number
    sql: ${TABLE}.sla_target_in_minutes ;;
    description: "Number of minutes set as the target for this metric by the SLA policy"
  }

  dimension: calendar_seconds_used_to_fulfill_sla {
    group_label: "2 - SLA Timer"
    label: "Calendar Seconds"
    type: number
    sql: ${TABLE}.calendar_seconds_used_to_fulfill_sla ;;
    description: "Number of calendar seconds used to fulfill the SLA. For FRT and NRT this is the number of seconds between SLA activated and SLA fulfilled.
    For other metrics, its the calendar_minutes_used_to_fulfill_sla * 60"
  }

  dimension: business_seconds_used_to_fulfill_sla {
    group_label: "2 - SLA Timer"
    label: "Business Seconds"
    type: number
    sql: ${TABLE}.business_seconds_used_to_fulfill_sla ;;
    description: "Number of business seconds used to fulfill the SLA. For FRT and NRT this is the number of seconds (excluding weekends) between SLA activated and SLA fulfilled.
    For other metrics, its the business_minutes_used_to_fulfill_sla * 60"
  }

  dimension: calendar_minutes_used_to_fulfill_sla {
    group_label: "2 - SLA Timer"
    label: "Calendar Minutes"
    type: number
    sql: ${TABLE}.calendar_minutes_used_to_fulfill_sla ;;
    description: "Total calendar minutes used to fulfill the SLA. This is pulled from the SLA policy calculation and excludes any time spent as paused."
  }

  dimension: business_minutes_used_to_fulfill_sla {
    group_label: "2 - SLA Timer"
    label: "Business Minutes"
    type: number
    sql: ${TABLE}.business_minutes_used_to_fulfill_sla ;;
    description: "Total business minutes used to fulfill the SLA. This is pulled from the SLA policy calculation and excludes any time spent as paused."
  }

  dimension: is_sla_breached {
    group_label: "3 - Breach"
    type: yesno
    sql: ${TABLE}.is_sla_breached ;;
    description: "Boolean to indicate if the SLA on the metric was breached."
  }

  dimension: is_metric_fulfilled {
    group_label: "3 - Fulfillment"
    type: yesno
    sql: ${TABLE}.is_metric_fulfilled ;;
    description: "Boolean to indicate if the metric was fulfilled."
  }

  dimension: has_sla_target {
    group_label: "0 - Has SLA Target?"
    type: yesno
    sql: ${TABLE}.has_sla_target ;;
    description: "Boolean to indicate if the metric has an SLA target applied. This can be from a manual calculation or from an SLA policy."
  }

  dimension: is_target_in_business_hours {
    group_label: "1 - SLA details"
    type: yesno
    sql: ${TABLE}.is_target_in_business_hours ;;
    description: ""
  }

  dimension_group: metric_activated_at {
    group_label: "0 - Metric Activated At"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.metric_activated_at ;;
    description: "Timestamp when the metric was first activated on this instance on this ticket
    eg.
    FRT - when the ticket was created
    RT - when the enduser sent a message
    TRT - when the ticket was created
    TPT - when the ticket was created"
  }

  dimension_group: metric_fulfilled_at {
    group_label: "3 - Fulfillment"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.metric_fulfilled_at ;;
    description: "Timestamp when the metric was last fulfilled for this instance on this ticket.
    eg.
    FRT - agent sends public reply
    RT - agent sends public reply
    TRT - ticket is solved
    TPT - ticket is solved"
  }

  dimension_group: sla_breached_at {
    group_label: "3 - Breach"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month
    ]
    sql: ${TABLE}.sla_breached_at ;;
    description: "Timestamp was the ticket was first breached on this instance on this ticket."
  }

#}

}
