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

  measure: active_quota_credits_users {
    type: count_distinct
    sql: CASE WHEN ${is_viewed_quota_credits} THEN ${salesforce_user_id} ELSE NULL END ;;
    description: "Count of distinct active users that accessed quota credits page"
    value_format_name: decimal_0
  }

  measure: active_accounts_page_users {
    type: count_distinct
    sql: CASE WHEN ${is_viewed_accounts} THEN ${salesforce_user_id} ELSE NULL END ;;
    description: "Count of distinct active users that accessed accounts page"
    value_format_name: decimal_0
  }

  measure: active_book_of_business_users {
    type: count_distinct
    sql: CASE WHEN ${is_viewed_book_of_business} THEN ${salesforce_user_id} ELSE NULL END ;;
    description: "Count of distinct active users that accessed book of business page"
    value_format_name: decimal_0
  }

  measure: active_client_intelligence_hub_users {
    type: count_distinct
    sql: CASE WHEN ${is_viewed_client_intel_hub} THEN ${salesforce_user_id} ELSE NULL END ;;
    description: "Count of distinct active users that accessed client intelligence hub page"
    value_format_name: decimal_0
  }

  measure: percent_quota_credits_users {
    type: number
    sql: ${active_quota_credits_users} / NULLIF(${total_users}, 0);;
    description: "Percentage of active users calculated by dividing active_quota_credits_users by total_users"
    value_format_name: percent_1
  }

  measure: percent_accounts_page_users {
    type: number
    sql: ${active_accounts_page_users} / NULLIF(${total_users}, 0);;
    description: "Percentage of active users calculated by dividing active_accounts_page_users by total_users"
    value_format_name: percent_1
  }

  measure: percent_book_of_business_users {
    type: number
    sql: ${active_book_of_business_users} / NULLIF(${total_users}, 0);;
    description: "Percentage of active users calculated by dividing is_viewed_book_of_business by total_users"
    value_format_name: percent_1
  }

  measure: percent_client_intelligence_hub_users {
    type: number
    sql: ${active_client_intelligence_hub_users} / NULLIF(${total_users}, 0);;
    description: "Percentage of active users calculated by dividing active_client_intelligence_hub_users by total_users"
    value_format_name: percent_1
  }

}
