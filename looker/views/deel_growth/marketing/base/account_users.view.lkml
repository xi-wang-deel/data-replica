view: account_users {
  sql_table_name:
    -- if dev -- dev_analytics.marketing.client_intelligence_account_users
    -- if prod -- analytics.marketing.client_intelligence_account_users
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NILAY TURMEN' ;;
## Created date:10/04/25;;
## Updated date:10/04/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################


  dimension: account_user_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.account_user_id ;;
    description: "Surrogate key generated from lead ID if one exists, otherwise contact ID"
  }

  dimension: contact_id {
    type: string
    sql: ${TABLE}.contact_id ;;
    description: "Identifier for a contact in Salesforce"
  }

  dimension: lead_id {
    type: string
    sql: ${TABLE}.lead_id ;;
    description: "Identifier for a lead in Salesforce"
  }

  dimension: account_id {
    type: string
    sql: ${TABLE}.account_id ;;
    description: "Account ID tied to the user's Contact on Salesforce"
  }

  dimension: prospect_id {
    type: string
    sql: ${TABLE}.prospect_id ;;
    description: "Surrogate key composed of contact ID | lead ID."
  }

  dimension: has_excluded_email_domain {
    type: yesno
    sql: ${TABLE}.has_excluded_email_domain ;;
    description: "Flag indicating if user has an email domain that should be excluded from lead scoring."
  }

  dimension: lifecycle_status {
    type: string
    sql: ${TABLE}.account_user_lifecycle_status ;;
    description: "Indicates whether the account user was classified as `new` or `existing` at the time of the creation."
  }

  dimension: last_marketing_qualified_reason {
    type: string
    sql: ${TABLE}.account_user_last_marketing_qualified_reason ;;
    description: "The most recent marketing qualified reason assigned to account user."
  }

  dimension: last_product_of_interest {
    type: string
    sql: ${TABLE}.account_user_last_product_of_interest ;;
    description: "The product from the most recent property assignment of user, used for efficient routing."
  }

  dimension: products_of_interest {
    type: string
    sql: ${TABLE}.account_user_products_of_interest ;;
    description: "The list of products reconciled from all marketing interactions of the account user."
  }

  dimension: account_user_event_history {
    type: string
    sql: ${TABLE}.account_user_event_history ;;
    description: "A record of the account user's interactions over time."
  }

  dimension_group: last_marketing_qualified {
    type: time
    timeframes: [date, day_of_month, week, month, quarter, year, raw]
    convert_tz: no
    datatype: date
    sql: ${TABLE}.account_user_last_marketing_qualified_at ;;
    description: "The most recent marketing qualified time stamped to account user."
  }

}
