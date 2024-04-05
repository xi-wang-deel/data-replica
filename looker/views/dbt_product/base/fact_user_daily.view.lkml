view: fact_user_daily {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.fact_user_daily
    -- if prod -- analytics.dbt_product.fact_user_daily
    ;;
##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PENKO_ATANASCHEV' ;;
## Created date:10/26/23;;
## Updated date:10/26/23;;
## Description:'Data Owner: Orest Tokovenko, Platform & HR\nSlack Channel ID: C05B5SLE8CX\nDev Owner: None\n\nThis table captures daily historical data for users, tracking their 2FA status, activity based on a 90-day login window, and categorizes their email domain as work or personal\n';;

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

  dimension: unique_id {
    type: string
    sql: ${TABLE}.unique_id ;;
    description: "unique surrogate key"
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


  dimension: user_id {
    type: number
    sql: ${TABLE}.user_id ;;
    description: "the user_id that corresponds to the user signing in"
  }

  dimension: is_2fa_enabled {
    type: yesno
    sql: ${TABLE}.is_2fa_enabled ;;
    description: "a flag that indicates whether the user has 2fa enabled or not"
  }

  dimension: is_90_day_active_user {
    type: yesno
    sql: ${TABLE}.is_90_day_active_user ;;
    description: "a flag that indicates whether the user signed in within the last 90 days relative to the spine date"
  }

  dimension: is_trusted_user_device {
    type: yesno
    sql: ${TABLE}.is_trusted_user_device ;;
    description: "a flag that indicates whether the user had a trusted device within the last 7 days relative to the spine date"
  }

  dimension: is_personal_email {
    type: yesno
    sql: ${TABLE}.is_personal_email ;;
    description: "a flag that indicates whether the email ends in a common email domain, it is flagged as a personal email"
  }

  dimension: trusted_device_expiry_days {
    type: number
    sql: ${TABLE}.trusted_device_expiry_days ;;
    description: "the number of days a user selected for their device to be trusted"
  }


#}

##################
#----MEASURES----#
##################

#{


#}

}
