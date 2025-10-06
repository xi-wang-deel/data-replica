view: fact_push_notification_tokens {
  sql_table_name:
   -- if dev -- dev_analytics.platform.fact_push_notification_tokens
   -- if prod -- analytics.platform.fact_push_notification_tokens
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'luiz.brito' ;;
## Created date:11/22/24;;
## Updated date:11/22/24;;
## Description:'This model provides active push notification tokens, capturing each user's opt-in status and method (device or app settings).';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate key with unique combination of fields"
    primary_key: yes
  }

  dimension: opt_in_event_id {
    type: string
    sql: ${TABLE}.opt_in_event_id ;;
    description: "ID for each opt-in event, representing a combination of user profile and device for push notification."
  }

  dimension: user_id {
    type: string
    sql: ${TABLE}.user_id ;;
    description: "The ID of the user to whom the token belongs."
  }

  dimension: push_notification_token_id {
    type: string
    sql: ${TABLE}.push_notification_token_id ;;
    description: "The ID of the push notification token."
  }

  dimension: device_id {
    type: string
    sql: ${TABLE}.device_id ;;
    description: "The unique ID for the device."
  }

  dimension: profile_id {
    type: string
    sql: ${TABLE}.profile_id ;;
    description: "The ID of the profile associated with the notification."
  }

  dimension: notification_preference_id {
    type: string
    sql: ${TABLE}.notification_preference_id ;;
    description: "The ID of the notification preference."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The ID of the organization associated with the notification preference."
  }

  dimension: team_id {
    type: string
    sql: ${TABLE}.team_id ;;
    description: "The ID of the team associated with the notification preference."
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}.profile_type ;;
    description: "The type of profile, e.g. client, contractor, direct_employee etc."
  }

  dimension: opt_in_method {
    type: string
    sql: ${TABLE}.opt_in_method ;;
    description: "Opt-in method, indicating whether the push notification opt-in was set by default on the device or explicitly in app settings."
  }

  dimension: is_push_notification_enabled {
    type: yesno
    sql: ${TABLE}.is_push_notification_enabled ;;
    description: "Indicates whether push notification is enabled for the user, based on current token and notification preference."
  }

  dimension: notification_format {
    type: string
    sql: ${TABLE}.notification_format ;;
    description: "Preferred format for the notification, can be `consolidated` or `instant`."
  }

  dimension: token_expiration_date {
    type: date
    sql: ${TABLE}.token_expiration_date ;;
    description: "The expiration date of the FCM token."
  }

  dimension_group: token_created_at {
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
    sql: ${TABLE}.token_created_at ;;
    description: "Timestamp when the token was created."
  }

  dimension_group: token_updated_at {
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
    sql: ${TABLE}.token_updated_at ;;
    description: "Timestamp when the token was updated."
  }

  dimension_group: preference_created_at {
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
    sql: ${TABLE}.preference_created_at ;;
    description: "Timestamp when notification preference was created."
  }

  dimension_group: preference_updated_at {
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
    sql: ${TABLE}.preference_updated_at ;;
    description: "Timestamp when notification preference was updated."
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_profiles {
    type: count_distinct
    description: "count distinct profiles"
    sql: ${profile_id};;
  }

#}

}
