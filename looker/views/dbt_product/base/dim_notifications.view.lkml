view: dim_notifications {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.dim_notifications
    -- if prod -- analytics.dbt_product.dim_notifications
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:02/09/24;;
## Updated date:02/09/24;;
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

  dimension: notification_id {
    type: number
    sql: ${TABLE}.notification_id ;;
    primary_key: yes
    description: "unique identifier for the record"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "unique identifier for the records organization"
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}.profile_id ;;
    description: "unique identifier for the records profile"
  }

  dimension: hris_profile_id {
    type: number
    sql: ${TABLE}.hris_profile_id ;;
    description: "Unique identifier for the hris profile"
  }

  dimension: title {
    type: string
    sql: ${TABLE}.title ;;
    description: "notification title shown"
  }

  dimension: description {
    type: string
    sql: ${TABLE}.description ;;
    description: "Notification description"
  }

  dimension: origin_code {
    type: string
    sql: ${TABLE}.origin_code ;;
    description: "where is the notification orginated"
  }

  dimension: action_text {
    type: string
    sql: ${TABLE}.action_text ;;
    description: "What action is the user prompted to perform"
  }

  dimension: icon {
    type: string
    sql: ${TABLE}.icon ;;
    description: "What icon is shown to the user"
  }

  dimension: code {
    type: string
    sql: ${TABLE}.code ;;
    description: "Notification type code which describes the action"
  }

  dimension: deel_team {
    type: string
    sql: ${TABLE}.deel_team ;;
    description: "what team is responsible of the notification"
  }

  dimension: is_read {
    type: yesno
    sql: ${TABLE}.is_read ;;
    description: "if teh user has read the notification or not"
  }

  dimension_group: seen_at {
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
    sql: ${TABLE}.seen_at ;;
    description: "timestamp for record read"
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
    description: "timestamp for record creation"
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
    description: "timestamp for record last update"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
