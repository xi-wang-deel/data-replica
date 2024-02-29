include: "/looker/views/dbt_product/base/dim_notifications.view.lkml"
view: +dim_notifications {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [profile_id,
      notification_id,
      description,
      action_text,
      code,
      is_read,
      seen_at_raw,
      created_at_raw
    ]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

  dimension: hours_to_read {
    type: number
    sql: datediff('hours', ${created_at_raw}, ${seen_at_raw});;
    description: "Number of hours to read notification since its creation"
  }

  dimension: days_since_unread_creation {
    type: number
    sql: case when ${is_read} = false then datediff('days', ${created_at_raw}, current_date()) else null end;;
    description: "Number of days that have passed since the creation of the notification without it being read"
  }

  dimension: is_read_in_first_week {
    type: yesno
    sql: case when datediff('hours', ${created_at_raw}, ${seen_at_raw}) < 168 then true else false end;;
    description: "Was the notification read in the first week after creation"
  }

#}

#######################
#  CUSTOM MEASURES  #
#######################

  measure: number_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Organizations that have a notification"
  }

  measure: number_profiles {
    type: count_distinct
    sql: ${profile_id} ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Profiles that have a notification"
  }

  measure: number_notifications {
    type: count_distinct
    sql: ${notification_id} ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Notifications"
  }

  measure: read_notifications {
    type: count_distinct
    sql: ${notification_id} ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Notifications that have been read"
    filters: [is_read: "true"]
  }

  measure: first_week_read_notifications {
    type: count_distinct
    sql: case when ${is_read_in_first_week} then ${notification_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Notifications that were read in the first week from their creation"
  }

  measure: pctg_read_notifications {
    type: number
    sql: ${read_notifications} / ${number_notifications} ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Measure for the pctg of Notifications that have been read"
  }

  measure: pctg_read_notifications_first_week {
    type: number
    sql: ${first_week_read_notifications} / ${number_notifications} ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Measure for the pctg of Notifications that were read in the first week since creation"
  }

  measure: avg_hours_to_read {
    type: average
    sql: ${hours_to_read} ;;
    drill_fields: [detail*]
    description: "Average number of hours it takes to read a notification since its creation"
    value_format_name: decimal_1
  }

  measure: median_hours_to_read {
    type: median
    sql: ${hours_to_read} ;;
    drill_fields: [detail*]
    description: "Median number of hours it takes to read a notification since its creation"
    value_format_name: decimal_1
  }

  measure: avg_days_since_unread_creation {
    type: average
    sql: ${days_since_unread_creation} ;;
    drill_fields: [detail*]
    description: "Average Number of days that have passed since the creation of the notification without it being read"
    value_format_name: decimal_1
  }

  measure: median_days_since_unread_creation {
    type: median
    sql: ${days_since_unread_creation} ;;
    drill_fields: [detail*]
    description: "Median Number of days that have passed since the creation of the notification without it being read"
    value_format_name: decimal_1
  }

}
