include: "../base/fact_wiki_maintenance_tickets.view.lkml"

view: +fact_wiki_maintenance_tickets {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'IGNACIO_CHAIA' ;;
## Created date:11/08/21;;
## Updated date:11/08/21;;
## Description:'This model consolidates maintenance ticket data, page maintenance cycles, and ticket status changes for reporting on the lifecycle and scheduling of maintenance tickets across pages.';;

#}

##################
#------SETS------#
##################

#{

  set: maintenance_tickets_details {
    fields: [maintenance_ticket_id, page_id, page_title, page_author_name, assignee_name, assignee_email, ticket_status, jira_issue_key, jira_issue_url,ticket_created_date,ticket_due_date, next_maintenance_cycle_at_date,  open_at_time, resolved_at_time, hours_open_to_resolved_status ]
  }

#######################
#------PARAMETERS-----#
#######################

#{

  parameter: timeframe_picker {
    label: "Time Aggregation"
    description: "Parameter to use in the dynamic timeframes which lets you have different date aggregations (Date, Week, Month, etc)"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  parameter: created_at_or_resolved_at_picker {
    hidden:  yes
    label: "Created at or Resolved at"
    description: "Parameter to use in the dynamic timeframes which lets you have different date aggregations (Created at, Resolved at, etc)"
    type: string
    allowed_value: { value: "Created at" }
    allowed_value: { value: "Resolved at" }
    default_value: "Created at"
  }


#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

  dimension: is_previous_maintenance_ticket {
    label: "Is Previous Cycle?"
    group_label: "0 - Maintenance Cycle Details"
    type: yesno
    sql: ${rank_newest} = 2;;
    description: "Indicates if the ticket is the previous cycle to the current cycle for the page."
  }

  dimension: dynamic_timeframe_created {
    group_label: "2 - Tickets Created At Timeframes"
    label: "Ticket Created Dynamic Timeframes"
    type: string
    description: "Dynamic timeframe which uses a parameter to track the different date aggregations of the moment the tickets were created"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${ticket_created_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${ticket_created_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${ticket_created_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${ticket_created_at_quarter})
    END ;;
  }

  dimension: dynamic_timeframe_resolved {
    hidden:  yes
    group_label: "2 - Dynamic Date Dimensions"
    label: "Resolved Dynamic Timeframes"
    type: string
    description: "Dynamic timeframe which uses a parameter to track the different date aggregations of the moment the tickets was resolved"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${resolved_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${resolved_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${resolved_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${resolved_at_quarter})
    END ;;
  }

  dimension: dynamic_timeframe_ticket_created_or_resolved {
    hidden:  yes
    group_label: "2 - Dynamic Date Dimensions"
    label: "Created or Resolved Dynamic Timeframes"
    type: string
    description: "Dynamic timeframe which uses a parameter to track the different date aggregations of the issue created date or resolved date by different timeframe aggregations"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' and {% parameter created_at_or_resolved_at_picker %} = 'Created at' THEN to_char(${ticket_created_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' and {% parameter created_at_or_resolved_at_picker %} = 'Created at' THEN to_char(${ticket_created_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' and {% parameter created_at_or_resolved_at_picker %} = 'Created at' THEN to_char(${ticket_created_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' and {% parameter created_at_or_resolved_at_picker %} = 'Created at' THEN to_char(${ticket_created_at_quarter})
    WHEN {% parameter timeframe_picker %} = 'Date' and {% parameter created_at_or_resolved_at_picker %} = 'Resolved at' THEN to_char(${resolved_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' and {% parameter created_at_or_resolved_at_picker %} = 'Resolved at' THEN to_char(${resolved_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' and {% parameter created_at_or_resolved_at_picker %} = 'Resolved at' THEN to_char(${resolved_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' and {% parameter created_at_or_resolved_at_picker %} = 'Resolved at' THEN to_char(${resolved_at_quarter})
    END ;;
  }

  dimension: dynamic_timeframe_next_maintenance_cycle {
    group_label: "3 - Ticket Next Cycle Date Timeframes"
    label: "Next Cycle Dynamic Timeframes"
    type: string
    description: "Dynamic timeframe which uses a parameter to track the different date aggregations of the next tentative date a new cycle will start for a ticket"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${next_maintenance_cycle_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${next_maintenance_cycle_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${next_maintenance_cycle_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${next_maintenance_cycle_at_quarter})
    END ;;
  }

#}



#######################
#      MEASURES       #
#######################

#{


#######################
#  General Measures.  #
#######################

#{

  measure: count_distinct {
    label: "# Tickets"
    group_item_label: "Count of Tickets"
    group_label: "2 - Various Count Of Tickets"
    type: count_distinct
    sql: ${maintenance_ticket_id} ;;
    drill_fields: [maintenance_tickets_details*]
    description: "Total count of tickets"
  }

  measure: count_currently_open_in_progress_overdue_tickets {
    type: count_distinct
    label: "# Open/In Progress Overdue Tickets"
    group_item_label: "Count Open/In Progress Overdue Tickets"
    group_label: "2 - Various Count Of Tickets"
    sql: case when ${is_overdue} = 'Yes' then ${maintenance_ticket_id} end ;;
    drill_fields: [maintenance_tickets_details*]
    description: "Total Tickects which current status is 'Open' or 'In Progress' and are overdue"
  }

  measure: count_resolved_overdue_tickets {
    type: count_distinct
    label: "# Resolved Overdue Tickets"
    group_item_label: "Count Resolved Overdue Tickets"
    group_label: "2 - Various Count Of Tickets"
    sql: case when ${was_overdue} = 'Yes' then ${maintenance_ticket_id} end ;;
    drill_fields: [maintenance_tickets_details*]
    description: "Total Tickects which were resolved after their overdue date"
  }

  measure: count_resolved_within_sla_tickets {
    type: count_distinct
    label: "# Resolved Tickets within their SLA"
    group_item_label: "Count Resolved Tickets within their SLA"
    group_label: "2 - Various Count Of Tickets"
    sql: case when ${was_overdue} = 'No' and ${was_resolved} = 'Yes' then ${maintenance_ticket_id} end ;;
    drill_fields: [maintenance_tickets_details*]
    description: "Total Tickects which were resolved within their SLA"
  }


  measure: count_open_in_progress_tickets {
    type: count_distinct
    label: "# Open/In Progress Tickets"
    group_item_label: "Count Open/In Progress Tickets"
    group_label: "2 - Various Count Of Tickets"
    sql: case when ${is_open} = 'Yes' then ${maintenance_ticket_id} end ;;
    drill_fields: [maintenance_tickets_details*]
    description: "Total Tickects which status is either 'Open' or 'In Progress'"
  }

  measure: count_resolved_tickets {
    type: count_distinct
    label: "# Resolved Tickets"
    group_item_label: "Count Resolved Tickets"
    group_label: "2 - Various Count Of Tickets"
    sql: case when ${was_resolved} = 'Yes' then ${maintenance_ticket_id} end ;;
    drill_fields: [maintenance_tickets_details*]
    description: "Total Tickects which were resolved"
  }

  measure: pct_resolved_maintenance_tickets {
    type: number
    label: "% Resolved Maintenance Tickets"
    group_label: "1 - Maintenance Cycle Productivy"
    value_format: "0.0%"
    sql: ${count_resolved_tickets}* 1.0 /NULLIF(${count_distinct},0) ;;
    drill_fields: [maintenance_tickets_details*]
    description: "% Number of Tickets that were resolved, over the Total Number of Articles Expected for Maintenance -- for the selected period."
  }

  measure: pct_resolved_within_sla_maintenance_tickets {
    type: number
    label: "% Resolved Maintenance Tickets - Within SLA"
    group_label: "1 - Maintenance Cycle Productivy"
    value_format: "0.0%"
    sql: ${count_resolved_within_sla_tickets} * 1.0 /NULLIF(${count_resolved_tickets},0) ;;
    drill_fields: [maintenance_tickets_details*]
    description: "% Number of Tickets that were resolved within the SLA, over the Total Number of Articles Expected for Maintenance -- for the selected period."
  }

  measure: pct_resolved_overdue_maintenance_tickets {
    type: number
    label: "% Resolved Maintenance Tickets - Overdue SLA"
    group_label: "1 - Maintenance Cycle Productivy"
    value_format: "0.0%"
    sql: ${count_resolved_overdue_tickets} * 1.0 /NULLIF(${count_resolved_tickets},0) ;;
    drill_fields: [maintenance_tickets_details*]
    description: "% Number of Tickets that were not resolved within the SLA, over the Total Number of Articles Expected for Maintenance -- for the selected period."
  }

  measure: pct_open_overdue_maintenance_tickets {
    type: number
    label: "% Open Maintenance Tickets - Overdue SLA"
    group_label: "1 - Maintenance Cycle Productivy"
    value_format: "0.0%"
    sql: ${count_currently_open_in_progress_overdue_tickets} * 1.0 /NULLIF(${count_open_in_progress_tickets},0) ;;
    drill_fields: [maintenance_tickets_details*]
    description: "% Number of Tickets that are Open or In Progress and with an SLA breach, over the Total Number of Open or In Progress Tickets"
  }

  measure: avg_hours_from_created_to_resolved {
    type: average
    label: "Avg hours from created to resolved"
    group_label: "1 - Maintenance Cycle Productivy"
    value_format: "0.0"
    sql: ${hours_open_to_resolved_status} ;;
    description: "Average Hours from Ticket was created to resolved"
    drill_fields: [maintenance_tickets_details*]
  }

  measure: median_hours_from_created_to_resolved {
    type: number
    label: "Median hours from created to resolved"
    group_label: "1 - Maintenance Cycle Productivy"
    value_format: "0.0"
    sql: median(${hours_open_to_resolved_status}) ;;
    description: "Median Hours from Ticket was created to resolved"
    drill_fields: [maintenance_tickets_details*]
  }

  measure: avg_days_from_created_to_resolved {
    type: average
    label: "Avg days from created to resolved"
    group_label: "1 - Maintenance Cycle Productivy"
    value_format: "0.0"
    sql: ${hours_open_to_resolved_status}/24 ;;
    description: "Average Days from Ticket was created to resolved"
    drill_fields: [maintenance_tickets_details*]
  }

  measure: median_days_from_created_to_resolved {
    type: number
    label: "Median days from created to resolved"
    group_label: "1 - Maintenance Cycle Productivy"
    value_format: "0.0"
    sql: median(${hours_open_to_resolved_status}/24) ;;
    description: "Median Days from Ticket was created to resolved"
    drill_fields: [maintenance_tickets_details*]
  }

#}



#}

}
