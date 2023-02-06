#  view: tickets_number_comments {
#   view_label: "Tickets Number of Comments"
#   sql_table_name: dbt_zendesk_support.zd_tickets_number_comment ;;
#
#   measure: count {
#     type: count
#     drill_fields: [detail*]
#   }
#
#   dimension: ticket_id {
#     type: number
#     sql: ${TABLE}."TICKET_ID" ;;
#   }
#
#   dimension: number_of_comments {
#     type: number
#     sql: ${TABLE}."NUMBER_OF_COMMENTS" ;;
#   }
#
#   dimension: number_of_ex_comments {
#     type: number
#     sql: ${TABLE}."NUMBER_OF_EX_COMMENTS" ;;
#   }
#
#   set: detail {
#     fields: [number_of_comments, tickets.ticket_link, tickets.created_date, tickets.status, tickets.via_channel, requester.name, tickets.subject,tickets_tag.tag,tickets.days_since_updated, assignee.name, groups.name]
#   }
# }
