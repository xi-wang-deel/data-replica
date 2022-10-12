include: "../../views/dbt_zendesk/*.view.lkml"

# explore: agent {
#   view_name: users
#   sql_always_where: ${is_agent} = TRUE;;
#   #extension: required
#
#   join: ticket_comment_response_times {
#     type: left_outer
#     relationship: one_to_many
#     sql_on: ${users.id} = ${ticket_comment_response_times.responding_agent_id} ;;
#   }
# }
