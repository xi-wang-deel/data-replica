view: fact_profile_events {
  sql_table_name:
   -- if dev -- dev_analytics.core.fact_profile_events
   -- if prod -- analytics.core.fact_profile_events
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:09/03/24;;
## Updated date:09/03/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: profile_event_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.profile_event_id ;;
    description: "profile event id"
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}.profile_id ;;
    description: "Link to profile table"
  }

  dimension: actor_id {
    type: number
    sql: ${TABLE}.actor_id ;;
    description: "Link to user table of who made the change"
  }

  dimension: actor_type {
    type: string
    sql: ${TABLE}.actor_type ;;
    description: "'AdminAgent' (admin) or 'Profile' (external)"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "Type of the change"
  }

  dimension: otp_provider {
    type: string
    sql: ${TABLE}.otp_provider ;;
    description: "Type of Provider for login"
  }

  dimension: grant_type {
    type: string
    sql: ${TABLE}.grant_type ;;
    description: "Type of Grant for login"
  }

  dimension: payload {
    type: string
    sql: ${TABLE}.payload ;;
    description: ""
  }

  dimension: is_using_2fa {
    type: yesno
    sql: ${TABLE}.is_using_2fa ;;
    description: "Indicates whether 2FA was used during login."
  }

  dimension: previous_event_value {
    type: string
    sql: ${TABLE}.previous_event_value ;;
    description: ""
  }

  dimension: new_event_value {
    type: string
    sql: ${TABLE}.new_event_value ;;
    description: ""
  }

  dimension: payment_transaction_id {
    type: number
    sql: ${TABLE}.payment_transaction_id ;;
    description: "References payments.transaction.id"
  }

  dimension: transaction_id {
    type: number
    sql: ${TABLE}.transaction_id ;;
    description: "References public.transaction.id"
  }

  dimension: withdrawal_id {
    type: number
    sql: ${TABLE}.withdrawal_id ;;
    description: "References public.withdrawal.id"
  }

  dimension: platform {
    type: string
    sql: ${TABLE}.platform ;;
    description: "only for logins, did the user log in using the app or web"
  }

  dimension: device {
    type: string
    sql: ${TABLE}.device ;;
    description: "what type of device the user logged in with"
  }

  dimension: operating_system {
    type: string
    sql: ${TABLE}.operating_system ;;
    description: "what type of os the user logged in with"
  }

  dimension: device_screen_height {
    type: number
    sql: ${TABLE}.device_screen_height ;;
    description: "what is the height of the device the user logged in with"
  }

  dimension: device_screen_width {
    type: number
    sql: ${TABLE}.device_screen_width ;;
    description: "what is the width of the device the user logged in with"
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "created at timestamp"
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
    description: "updated at timestamp"
  }

  dimension: deletion_type {
    type: string
    sql: ${TABLE}.deletion_type ;;
    description: "this tracks how profiles delete their accounts using one of two ways: admin or self-serve"
  }

}
