include: "/looker/views/dbt_product/base/fact_user_daily.view.lkml"
view: +fact_user_daily {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PENKO_ATANASCHEV' ;;
## Created date:10/26/23;;
## Updated date:10/26/23;;
## Description:'Data Owner: Orest Tokovenko, Platform & HR\n
##Slack Channel ID: C05B5SLE8CX
##This table captures daily historical data for users, tracking their 2FA status, activity based on a 90-day login window,
##and categorizes their email domain as work or personal';;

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

########################
#------PARAMETERS------#
########################

  parameter: timeframe_picker {
    label: "Date Aggregation"
    description: "A parameter used to change the date aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: is_personal_email {
    type: yesno
    sql: ${TABLE}.is_personal_email ;;
    description: "a flag that indicates whether the email ends in a common email domain, it is flagged as a personal email"
  }

  dimension: trusted_expiry_expiry_days{
    type: number
    sql: ${TABLE}.trusted_expiry_expiry_days ;;
    description: "the number of days a user selected for their device to be trusted"
  }

  dimension_group: Reporting {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.spine_date ;;
  }

  dimension: dynamic_timeframe_sent {
    type: string
    description: "A dimension used to change the aggregation of the sent date"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${Reporting_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${Reporting_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${Reporting_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${Reporting_quarter})
    END ;;
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
  }

  measure: count_distinct_users {
    label: "Total Users"
    description: "The total count of users"
    type: count_distinct
    sql: ${user_id} ;;
  }

  measure: count_mfa_users {
    label: "Total Users with MFA enabled"
    description: "The total distinct count of MFA enabled users"
    type: count_distinct
    sql: case when ${is_2fa_enabled} = true then ${user_id} end;;
  }

  measure: count_mfa_active_users {
    label: "Total Active Users with MFA enabled"
    description: "The total distinct count of MFA enabled users"
    type: count_distinct
    sql: case when ${is_2fa_enabled} = true and ${is_90_day_active_user} = true then ${user_id} end;;
  }

  measure: count_email_otp_users {
    label: "Total Users with Email OTP enabled"
    description: "The total distinct count of Email OTP enabled users"
    type: count_distinct
    sql: case when ${is_2fa_enabled} = false then ${user_id} end;;
  }

  measure: count_email_otp_active_users {
    label: "Total Active Users with Email OTP enabled"
    description: "The total distinct count of Email OTP enabled users"
    type: count_distinct
    sql: case when ${is_2fa_enabled} = false and ${is_90_day_active_user} = true then ${user_id} end;;
  }

  measure: count_active_users {
    label: "Total Active users"
    description: "The total distinct count 90 days active user. If a user had a login in the last 90 days from the specified date"
    type: count_distinct
    sql: case when ${is_90_day_active_user} = true then ${user_id} end;;
  }

  measure: count_users_with_trusted_device {
    label: "Total Users with enabled Trusted Device"
    description: "The total distinct count of the users which have a trusted device enabled as of the specified date. A trusted device is active 7 days after the user marks this device as trusted"
    type: count_distinct
    sql: case when ${is_trusted_user_device} = true then ${user_id} end;;
  }

  measure: count_active_users_with_trusted_device {
    label: "Total Active Users with enabled Trusted Device"
    description: "The total distinct count of the users which have a trusted device enabled as of the specified date. A trusted device is active 7 days after the user marks this device as trusted"
    type: count_distinct
    sql: case when ${is_trusted_user_device} = true and ${is_90_day_active_user} = true then ${user_id} end;;
  }

  measure: active_users_over_total_users_ratio {
    label: "Ratio - Active users over Total Users"
    description: "Total Active Users over Total Users"
    type: number
    value_format: "0.0%"
    sql: ${count_active_users} / nullif(${count_distinct_users},0);;
  }

  measure: active_users_with_mfa_enabled_over_total_active_users {
    label: "Ratio - Active MFA enabled users over Total Active users"
    description: "The total distinct count of the users with MFA enabled over Total Active Users"
    type: number
    value_format: "0.0%"
    sql: ${count_mfa_active_users} / nullif(${count_active_users},0);;
  }

  measure: users_with_trusted_devices_over_total_active_usersratio {
    label: "Ratio - Active Users with Trusted Devices over Total Active users"
    description: "The total distinct count of the users which have a trusted device enabled over Total Active Users"
    type: number
    value_format: "0.0%"
    sql: ${count_active_users_with_trusted_device} / nullif(${count_active_users},0);;
  }

  measure: users_with_email_otp_enabled_over_total_active_users {
    label: "Ratio - Active Email OTP enabled users over Total Active users"
    description: "The total distinct count of the users which have a trusted device enabled as of the specified date. A trusted device is active 7 days after the user marks this device as trusted"
    type: number
    value_format: "0.0%"
    sql: ${count_email_otp_active_users} / nullif(${count_active_users},0);;
  }

#}

}
