include: "../base/zendesk_support_deel__slas.view.lkml"
view: +zendesk_support_deel__slas {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH WEBB' ;;
## Created date:10/05/24;;
## Updated date:10/05/24;;
## Description:' 'SLAs Extended;;

#}

##################
#------SETS------#
##################

#{

  set: sla_detail {
    fields: [ticket_id, metric, calendar_minutes_used_to_fulfill_sla, business_minutes_used_to_fulfill_sla, sla_target_in_minutes]
  }

#}

##################
#---PARAMETERS---#
##################

#{



#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: calendar_hours_used_to_fulfill_sla {
    group_label: "2 - SLA Timer"
    label: "Calendar Hours"
    type: number
    sql: ${calendar_seconds_used_to_fulfill_sla}/3600 ;;
    description: "Number of calendar hours used to fulfill the SLA. For FRT and NRT this is the number of seconds between SLA activated and SLA fulfilled.
    For other metrics, its the calendar_minutes_used_to_fulfill_sla * 60"
    value_format_name: decimal_1
  }

  dimension: business_hours_used_to_fulfill_sla {
    group_label: "2 - SLA Timer"
    label: "Business Hours"
    type: number
    sql: ${business_seconds_used_to_fulfill_sla}/3600 ;;
    description: "Number of business hours used to fulfill the SLA. For FRT and NRT this is the number of seconds between SLA activated and SLA fulfilled.
    For other metrics, its the business_minutes_used_to_fulfill_sla * 60"
    value_format_name: decimal_1
  }

  dimension: calendar_days_used_to_fulfill_sla {
    group_label: "2 - SLA Timer"
    label: "Calendar Days"
    type: number
    sql: ${calendar_seconds_used_to_fulfill_sla}/86400 ;;
    description: "Number of days hours used to fulfill the SLA. For FRT and NRT this is the number of seconds between SLA activated and SLA fulfilled.
    For other metrics, its the calendar_minutes_used_to_fulfill_sla * 60"
    value_format_name: decimal_1
  }

  dimension: business_days_used_to_fulfill_sla {
    group_label: "2 - SLA Timer"
    label: "Business Days"
    type: number
    sql: ${business_seconds_used_to_fulfill_sla}/86400 ;;
    description: "Number of business days used to fulfill the SLA. For FRT and NRT this is the number of seconds between SLA activated and SLA fulfilled.
    For other metrics, its the business_minutes_used_to_fulfill_sla * 60"
    value_format_name: decimal_1
  }

  dimension: sla_target_in_hours {
    group_label: "1 - SLA details"
    label: "SLA Target in Hours"
    type: number
    sql: ${sla_target_in_minutes}/60 ;;
    description: "Number of business days used to fulfill the SLA. For FRT and NRT this is the number of seconds between SLA activated and SLA fulfilled.
    For other metrics, its the business_minutes_used_to_fulfill_sla * 60"
    value_format_name: decimal_1
  }

#}

##################
#---MEASURES---  #
##################

#{
  measure: count_metric_instances_without_sla {
    group_label: "Instances"
    label: "Count Instances without an SLA"
    type: count_distinct
    sql: ${unique_key} ;;
    filters: [has_sla_target: "no"]
    description: "Number of instances without an SLA"
  }

  measure: count_metric_instances {
    group_label: "Instances"
    label: "Count Instances"
    type: count_distinct
    sql: ${unique_key} ;;
    description: "Number of instances with or without an SLA"
  }

  measure: count_sla_breaches {
    group_label: "Breaches"
    label: "Count SLA Breaches"
    type: count_distinct
    sql: ${unique_key} ;;
    filters: [is_sla_breached: "yes"]
    description: "Number of SLA breached instances"
  }

  measure: count_sla_adherence {
    group_label: "Adherence"
    label: "Count SLA Adherence"
    type: count_distinct
    sql: ${unique_key} ;;
    filters: [is_sla_breached: "no", has_sla_target: "yes"]
    description: "Number of SLA instances fulfilled on time"
  }

  measure: count_sla_instances {
    group_label: "Instances"
    label: "Count SLA Instances"
    type: count_distinct
    sql: ${unique_key} ;;
    filters: [has_sla_target: "yes"]
    description: "Number of SLA instances"
  }

  measure: count_sla_breached_tickets {
    group_label: "Breaches"
    label: "Count SLA Breached Tickets"
    type: count_distinct
    sql: ${ticket_id} ;;
    filters: [is_sla_breached: "yes"]
    description: "Number of SLA breached tickets"
  }

  measure: count_sla_adhered_tickets {
    group_label: "Adherence"
    label: "Count SLA Adhered Tickets"
    type: count_distinct
    sql: ${ticket_id} ;;
    filters: [is_sla_breached: "no", has_sla_target: "yes"]
    description: "Number of SLA tickets with an SLA adhered to"
  }

  measure: count_sla_tickets {
    group_label: "Instances"
    label: "Count SLA Tickets"
    type: count_distinct
    sql: ${ticket_id} ;;
    description: "Number of SLA tickets"
  }

  measure: pct_sla_breached_instances {
    group_label: "Breaches"
    label: "% SLA breaches"
    type: number
    sql: ${count_sla_breaches} / nullif(${count_sla_instances}, 0);;
    description: "% of SLA instances that are breached"
    value_format_name: percent_2
  }

  measure: pct_sla_breached_tickets {
    group_label: "Breaches"
    label: "% breached tickets"
    type: number
    sql: ${count_sla_breached_tickets} / nullif(${count_sla_tickets}, 0);;
    description: "% of tickets that are breached"
    value_format_name: percent_2
  }

  measure: pct_sla_adherence {
    group_label: "Adherence"
    label: "% SLA adherence"
    type: number
    sql: ${count_sla_adherence} / nullif(${count_sla_instances}, 0);;
    description: "% of SLA instances that are met"
    value_format_name: percent_2
  }

  measure: last_applied_at {
    group_label: "Applied At"
    label: "Last Applied At"
    type: date_time
    sql: max(${metric_activated_at_raw}) ;;
    description: "Last time that the SLA was applied"
  }

  measure: first_applied_at {
    group_label: "Applied At"
    label: "First Applied At"
    type: date_time
    sql: min(${metric_activated_at_raw}) ;;
    description: "First time that the SLA was applied"
  }
#}

}
