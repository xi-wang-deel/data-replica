view: dim_deel_engage_company_users {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_company_users
   -- if prod -- analytics.engage.dim_deel_engage_company_users
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PENKO_ATANASCHEV' ;;
## Created date:06/04/24;;
## Updated date:06/04/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: company_user_id {
    type: string
    sql: ${TABLE}.company_user_id ;;
    description: "The unique key"
  }

  dimension: company_id {
    type: number
    sql: ${TABLE}.company_id ;;
    description: "A unique identifier for the company within the Zavvy system"
  }

  dimension: user_id {
    type: number
    sql: ${TABLE}.user_id ;;
    description: "A unique identifier for the user within the Zavvy system"
  }

  dimension: invited_by_user_id {
    type: number
    sql: ${TABLE}.invited_by_user_id ;;
    description: "The ID of the user who invited this company user"
  }

  dimension: slack_user_id {
    type: string
    sql: ${TABLE}.slack_user_id ;;
    description: "The Slack user ID"
  }

  dimension: ms_teams_user_id {
    type: string
    sql: ${TABLE}.ms_teams_user_id ;;
    description: "The Microsoft Teams user ID"
  }

  dimension: ms_bot_teams_channel_acc_id {
    type: string
    sql: ${TABLE}.ms_bot_teams_channel_acc_id ;;
    description: "The Microsoft Teams channel account ID for the user"
  }

  dimension: latest_analytics_company_user_snapshot_id {
    type: number
    sql: ${TABLE}.latest_analytics_company_user_snapshot_id ;;
    description: "The ID of the latest analytics snapshot for this company user"
  }

  dimension: sendinblue_contact_id {
    type: number
    sql: ${TABLE}.sendinblue_contact_id ;;
    description: "The Sendinblue contact ID for the user"
  }

  dimension: email {
    type: string
    sql: ${TABLE}.email ;;
    description: "The user's email address"
  }

  dimension: invite_code {
    type: string
    sql: ${TABLE}.invite_code ;;
    description: "The invitation code sent to the user"
  }

  dimension: mailchimp_subscriber_hash {
    type: string
    sql: ${TABLE}.mailchimp_subscriber_hash ;;
    description: "The Mailchimp subscriber hash for the user"
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: "The user's job title"
  }

  dimension: work_email {
    type: string
    sql: ${TABLE}.work_email ;;
    description: "The user's work email address"
  }

  dimension: private_email {
    type: string
    sql: ${TABLE}.private_email ;;
    description: "The user's private email address"
  }

  dimension: timezone_name {
    type: string
    sql: ${TABLE}.timezone_name ;;
    description: "The user's timezone name"
  }

  dimension: auto_generated_tz_name {
    type: string
    sql: ${TABLE}.auto_generated_tz_name ;;
    description: "The automatically generated timezone name for the user"
  }

  dimension: is_ms_teams_guest {
    type: yesno
    sql: ${TABLE}.is_ms_teams_guest ;;
    description: "A boolean flag indicating whether the user is a guest in Microsoft Teams"
  }

  dimension: should_send_invitation {
    type: yesno
    sql: ${TABLE}.should_send_invitation ;;
    description: "A boolean flag indicating whether an invitation should be sent to the user"
  }

  dimension: is_active_on_zavvy {
    type: yesno
    sql: ${TABLE}.is_active_on_zavvy ;;
    description: "A boolean flag indicating whether the user is active on Zavvy"
  }

  dimension: date_of_birth {
    type: date
    sql: ${TABLE}.date_of_birth ;;
    description: "The user's date of birth"
  }

  dimension: hire_date {
    type: date
    sql: ${TABLE}.hire_date ;;
    description: "The user's hire date"
  }

  dimension_group: delete_requested_at {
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
    sql: ${TABLE}.delete_requested_at ;;
    description: "The timestamp when the user account deletion was requested"
  }

  dimension_group: invite_expires_at {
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
    sql: ${TABLE}.invite_expires_at ;;
    description: "The timestamp when the user's invitation expires"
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
    description: "The timestamp when the user account was created"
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
    description: "The timestamp when the user account was last updated"
  }

  dimension_group: hired_at {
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
    sql: ${TABLE}.hired_at ;;
    description: "The timestamp when the user was hired"
  }

  dimension_group: termination_at {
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
    sql: ${TABLE}.termination_at ;;
    description: "The timestamp when the user's employment was terminated"
  }

  dimension_group: last_invite_scheduled_at {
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
    sql: ${TABLE}.last_invite_scheduled_at ;;
    description: "The timestamp when the user's last invitation was scheduled"
  }

  dimension_group: active_on_zavvy_at {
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
    sql: ${TABLE}.active_on_zavvy_at ;;
    description: "The timestamp when the user became active on Zavvy"
  }

  dimension_group: soft_deleted_at {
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
    sql: ${TABLE}.soft_deleted_at ;;
    description: "The timestamp when the user account was soft deleted"
  }

  dimension: first_name {
    type: string
    sql: ${TABLE}.first_name ;;
    description: "The user's first name"
  }

  dimension: last_name {
    type: string
    sql: ${TABLE}.last_name ;;
    description: "The user's last name"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: yes
    type: count
    drill_fields: [detail*]
  }

#}

}
