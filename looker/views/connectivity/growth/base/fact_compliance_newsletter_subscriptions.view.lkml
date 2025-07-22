view: fact_compliance_newsletter_subscriptions {
  sql_table_name:
   -- if dev -- dev_analytics.product_growth.fact_compliance_newsletter_subscriptions
   -- if prod -- analytics.product_growth.fact_compliance_newsletter_subscriptions
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LUIZ_BRITO' ;;
## Created date:07/22/25;;
## Updated date:07/22/25;;
## Description:'Contains data about users (prospects & clients) that subscribed to the compliance newsletter';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    primary_key: yes
    description: "Surrogate key with unique combination of fields"
  }

  dimension: compliance_newsletter_user_id {
    type: string
    sql: ${TABLE}.compliance_newsletter_user_id ;;
    description: "ID of a prospect subscribed to the compliance newsletter. "
  }

  dimension: profile_id {
    type: string
    sql: ${TABLE}.profile_id ;;
    description: "ID of the user profile who set compliance email preferences."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "ID of the organization the profile belongs to."
  }

  dimension: user_type {
    type: string
    sql: ${TABLE}.user_type ;;
    description: "Indicates whether the subscriber is a client or a prospect."
  }

  dimension: subscription_source {
    type: string
    sql: ${TABLE}.subscription_source ;;
    description: "Source through which the user subscribed, e.g. self_signup, crm."
  }

  dimension: frequency {
    type: string
    sql: ${TABLE}.frequency ;;
    description: "Newsletter delivery frequency (e.g., daily, weekly)."
  }

  dimension: countries {
    type: string
    sql: ${TABLE}.countries ;;
    description: "List of countries the user selected to receive compliance updates for."
  }

  dimension: compliance_categories {
    type: string
    sql: ${TABLE}.compliance_categories ;;
    description: "List of compliance topics the user opted into."
  }

  dimension_group: subscribed_at {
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
    sql: ${TABLE}.subscribed_at ;;
    description: "Timestamp when the user subscribed to the compliance newsletter."
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "The timestamp when the row was updated."
  }

#}

}
