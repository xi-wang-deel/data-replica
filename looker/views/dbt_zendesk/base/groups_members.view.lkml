#include: "groups_members.view.lkml"
#
#
#view: groups_members {
#  sql_table_name: dbt_zendesk_support.zendesk_support_deel__groups_members ;;
#
#  ### Field descriptions source: https://developer.zendesk.com/rest_api/docs/support/group_memberships
#
#  dimension: id {
#    primary_key: yes
#    type: number
#    sql: ${TABLE}.group_member_id ;;
#    description: "Group member ID. Automatically assigned upon creation"
#  }
#
#  dimension: group_id {
#    type: number
#    # hidden: yes
#    sql: ${TABLE}.group_id ;;
#    description: "The ID of a group"
#  }
#
#  dimension: user_id {
#    type: number
#    # hidden: yes
#    sql: ${TABLE}.user_id ;;
#    description: "The ID of an agent"
#  }
#
#  measure: count {
#    type: count
#    drill_fields: [detail*]
#  }
#
#  # ----- Sets of fields for drilling ------
#  set: detail {
#    fields: [
#      id,
#      groups.name,
#      groups.id,
#      users.id,
#      users.name
#    ]
#  }
#}
#
