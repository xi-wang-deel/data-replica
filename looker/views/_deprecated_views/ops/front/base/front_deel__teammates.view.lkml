#view: front_deel__teammates {
#  sql_table_name:
#    -- if dev -- dev_analytics.ops.front_deel__teammates
#    -- if prod -- analytics.ops.front_deel__teammates
#    ;;
#
###################
##---VIEW ADMIN---#
###################
#
##{
#
### Owner:'HANNAH_WEBB' ;;
### Created date:02/26/24;;
### Updated date:02/26/24;;
### Description:' "Front Teammates" creates a profile for each Deel/Legalpad user of Front. It can be used to #drill down into actions on Front Conversations and Front Messages. ';;
#
##}
#
###################
##------SETS------#
###################
#
##{
#
#  set: detail {
#    fields: [
#    ]
#  }
#
##}
#
###################
##---DIMENSIONS---#
###################
#
##{
#
#  dimension: teammate_id {
#    primary_key: yes
#    type: string
#    sql: ${TABLE}.teammate_id ;;
#    description: "Teammate/User Table Unique Identifier"
#  }
#
#  dimension: teammate_email {
#    type: string
#    sql: ${TABLE}.teammate_email ;;
#    description: "User email"
#  }
#
#  dimension: teammate_username {
#    type: string
#    sql: ${TABLE}.teammate_username ;;
#    description: "User display name"
#  }
#
#  dimension: teammate_first_name {
#    type: string
#    sql: ${TABLE}.teammate_first_name ;;
#    description: "User first name"
#  }
#
#  dimension: teammate_last_name {
#    type: string
#    sql: ${TABLE}.teammate_last_name ;;
#    description: "User last name"
#  }
#
#  dimension: team_name {
#    type: string
#    sql: ${TABLE}.team_name ;;
#    description: "Team Display Name"
#  }
#
#  dimension: is_teammate_admin {
#    type: yesno
#    sql: ${TABLE}.is_teammate_admin ;;
#    description: "True if User is admin"
#  }
#
#  dimension: is_teammate_available {
#    type: yesno
#    sql: ${TABLE}.is_teammate_available ;;
#    description: "True if User is available"
#  }
#
##}
#
###################
##----MEASURES----#
###################
#
##{
#
#  measure: count {
#    hidden: no
#    type: count
#    drill_fields: [detail*]
#  }
#
##}
#
#}
#
