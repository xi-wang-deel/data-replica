# include: "tickets.explore.lkml"
#
# view: requester_facts {
#   sql_table_name: dbt_zendesk_support.zd_requester_facts ;;
#
#   dimension: id {
#     type: number
#     primary_key: yes
#     description: "User ID of requester"
#   }
#   dimension: count_open_tickets {
#     type: number
#   }
#   dimension: count_solved_tickets {
#     type: number
#   }
#
#   measure: number_of_open_tickets {
#     type: sum
#     sql: ${TABLE}.count_open_tickets ;;
#     value_format_name: decimal_0
#   }
#
#   measure: number_of_solved_tickets {
#     type: sum
#     sql: ${TABLE}.count_solved_tickets ;;
#     value_format_name: decimal_0
#   }
# }
#
