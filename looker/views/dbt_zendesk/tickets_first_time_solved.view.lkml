# include: "tickets_history_fact.view.lkml"
#
# view: tickets_first_time_solved {
#   view_label: "Tickets First Time Solved"
#   sql_table_name: dbt_zendesk_support.zd_tickets_first_time_solved ;;
#
#
#   dimension: ticket_id {
#     type: number
#     sql: tickets_first_time_solved.ticket_id ;;
#     hidden: yes
#     primary_key: yes
#   }
#
#   dimension: user_who_first_solved {
#     type: string
#     sql: tickets_first_time_solved.name ;;
#   }
#
#
# }
