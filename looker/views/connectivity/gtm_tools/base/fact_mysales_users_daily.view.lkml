view: fact_mysales_users_daily {
  sql_table_name:
   -- if dev -- dev_analytics.connectivity.fact_mysales_users_daily
   -- if prod -- analytics.connectivity.fact_mysales_users_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LUIZ_BRITO' ;;
## Created date:05/07/25;;
## Updated date:05/07/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate key with unique combination of fields"
  }

  dimension_group: reporting_date {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reporting_date ;;
    description: "The date of reporting"
  }

  dimension: salesforce_user_id {
    type: string
    sql: ${TABLE}.salesforce_user_id ;;
    description: "Identifier for a user (Deel employee) in Salesforce"
  }

  dimension: profile_id {
    type: string
    sql: ${TABLE}.profile_id ;;
    description: "The id associated with one of the users' profiles which can only be associated
    with a single user_id. This id is only used in the back-end of the app"
  }

  dimension: is_active_mysales_user {
    type: yesno
    sql: ${TABLE}.is_active_mysales_user ;;
    description: "Checks if user viewed any MySales page"
  }

  dimension: is_viewed_quota_credits {
    type: yesno
    sql: ${TABLE}.is_viewed_quota_credits ;;
    description: "Checks if user viewed Quota Credits Page"
  }

  dimension: is_viewed_accounts {
    type: yesno
    sql: ${TABLE}.is_viewed_accounts ;;
    description: "Checks if user viewed Accounts Page"
  }

  dimension: is_viewed_book_of_business {
    type: yesno
    sql: ${TABLE}.is_viewed_book_of_business ;;
    description: "Checks if user viewed Book of Business Page"
  }

  dimension: is_viewed_client_intel_hub {
    type: yesno
    sql: ${TABLE}.is_viewed_client_intel_hub ;;
    description: "Checks if user viewed Client Intelligence Hub Page"
  }

  dimension: email {
    type: string
    sql: ${TABLE}.email ;;
    description: "The user's email"
  }

  dimension: sales_role {
    type: string
    sql: ${TABLE}.sales_role ;;
    description: "Mapping from role_c to determine if AE, GWC or SDR"
  }

  dimension: region {
    type: string
    sql: ${TABLE}.region ;;
    description: "The user's region (note: stamped when the user was created; regional definitions can change over time)"
  }

  dimension: segment {
    type: string
    sql: ${TABLE}.segment ;;
    description: "Mapping from user_sales_segment_c since its introduction in August 2024; from the preceding field segment_c before_that"
  }

  dimension: products {
    type: string
    sql: ${TABLE}.products ;;
    description: "The products the user is currently responsible (EG EOR/IC)"
  }

  dimension: is_manager {
    type: yesno
    sql: ${TABLE}.is_manager ;;
    description: "Checks if the employee is a manager"
  }
#}

}
