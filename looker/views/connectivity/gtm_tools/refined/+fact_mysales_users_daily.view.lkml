include: "../base/fact_mysales_users_daily.view.lkml"

view: +fact_mysales_users_daily {

##################
#---VIEW ADMIN---#
##################

## Owner: Luiz Brito
## Created date: 2025-03-18
## Updated date: 2025-03-18
## Description: Metrics on demo account generation attempts


##################
#---PARAMETERS---#
##################

#{
#}

############
#---SETS---#
############

#{
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
#}

#################
#--- MEASURES ---#
#################

#{
  measure: active_mysales_users {
  type: count_distinct
  sql: CASE WHEN ${is_active_mysales_user} THEN ${salesforce_user_id} ELSE NULL END ;;
  description: "Count of distinct active users that accessed any MySales page"
  value_format_name: decimal_0
}

  measure: total_users {
    type: count_distinct
    sql: ${salesforce_user_id} ;;
    description: "Count of distinct total users from salesforce"
    value_format_name: decimal_0
  }

  measure: percent_active_users {
    type: number
    sql: ${active_mysales_users} / NULLIF(${total_users}, 0);;
    description: "Percentage of active users calculated by dividing active_my_sales_users by total_users"
    value_format_name: percent_1
  }
}
