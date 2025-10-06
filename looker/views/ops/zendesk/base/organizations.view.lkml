#include: "organizations.view.lkml"
#
#view: organizations {
#  sql_table_name:
#    -- if dev -- dev_analytics.zendesk.zendesk_support_deel__organizations
#    -- if prod -- analytics.zendesk.zendesk_support_deel__organizations
#    ;;
###################
##---VIEW ADMIN---#
###################
#
##{
#
### Owner:'JAVIER_GAMBOA' ;;
### Created date:12/14/21;;
### Updated date:12/14/24;;
### Description:' 'Organizations base table;;
#
##}
#
###################
##---DIMENSIONS---#
###################
#
##{
#
# dimension: id {
#   primary_key: yes
#   type: number
#   sql: ${TABLE}.organization_id ;;
#   description: "Organization ID. Automatically assigned when the organization is created"
# }
#
#  dimension_group: created {
#    type: time
#    timeframes: [
#      raw,
#      time,
#      date,
#      week,
#      month,
#      quarter,
#      year
#    ]
#    sql: ${TABLE}.created_at ;;
#    description: "The time the organization was created"
#  }
#
# #dimension: details {
# #  type: string
# #  sql: ${TABLE}.details ;;
# #  description: "Any details obout the organization, such as the address"
# #}
#
# #dimension: external_id {
# #  type: string
# #  sql: ${TABLE}.external_id ;;
# #  description: "A unique external ID to associate organizations to an external record"
# #}
#
# #dimension: group_id {
# #  type: number
# #  # hidden: yes
# #  sql: ${TABLE}.group_id ;;
# #  description: "New tickets from users in an organization are automatically put in a group"
# #}
#
#  dimension: name {
#    type: string
#    sql: ${TABLE}.name ;;
#    description: "A unique name for the organization"
#  }
#
## dimension: notes {
##   type: string
##   sql: ${TABLE}.notes ;;
##   description: "Any notes you have about the organization"
## }
#
## dimension: shared_comments {
##   type: yesno
##   sql: ${TABLE}.is_shared_comments ;;
##   description: "End users in this organization are able to see each other's comments on tickets"
## }
#
## dimension: shared_tickets {
##   type: yesno
##   sql: ${TABLE}.is_shared_tickets ;;
##   description: "End users in this organization are able to see each other's tickets"
## }
#
## dimension_group: updated {
##   type: time
##   timeframes: [
##     raw,
##     time,
##     date,
##     week,
##     month,
##     quarter,
##     year
##   ]
##   sql: ${TABLE}.updated_at ;;
##   description: "The time of the last update of the organization"
## }
#
## dimension: url {
##   type: string
##   sql: ${TABLE}.url ;;
##   description: "The API URL of this organization"
## }
#
## measure: count {
##   type: count
##   drill_fields: [detail*]
## }
#
## # ----- Sets of fields for drilling ------
## set: detail {
##   fields: [
##     id,
##     name,
##     groups.name,
##     groups.id,
##     organizations_member.count,
##     tickets.ticket_link,
##     tickets.priority,
##     tickets.status,
##     users.count
##   ]
## }
#
##}
#}
#
