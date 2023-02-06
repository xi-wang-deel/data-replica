# view: tickets_reopened{
#   view_label: "Tickets Reopened"
#   sql_table_name: dbt_zendesk_support.zd_tickets_reopened ;;
#
#   measure: count {
#     type: count
#     drill_fields: [detail*]
#   }
#
#   measure: median_times_reopened {
#     type: number
#     sql: median(${reopened}) ;;
#     drill_fields: [detail*]
#   }
#
#   measure: avg_times_reopened {
#     type: average
#     value_format: "0.00"
#     sql: ${reopened} ;;
#     drill_fields: [detail*]
#   }
#
#   dimension: ticket_id {
#     primary_key: yes
#     type: number
#     sql: ${TABLE}."TICKET_ID" ;;
#   }
#
#   dimension: reopened {
#     type: number
#     sql: ${TABLE}."REOPENED" ;;
#   }
#
#   set: detail {
#     fields: [tickets.ticket_link, tickets.created_date, tickets.status, tickets.via_channel, requester.name, tickets.subject,tickets_tag.tag, assignee.name, groups.name, reopened, tickets.hours_to_first_response,tickets.days_to_solve, tickets_rating.score, tickets_rating.comment]
#   }
# }
