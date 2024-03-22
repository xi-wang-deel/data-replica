view: dim_email_notification_settings {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.dim_email_notification_settings
    -- if prod -- analytics.dbt_product.dim_email_notification_settings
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

  dimension: email_preferences_id {
    type: number
    sql: ${TABLE}.email_preferences_id ;;
    description: "Unique Id of the record"
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}.profile_id ;;
    description: "Unique Id for the records profile"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Unique Id for the records organization"
  }

  dimension: notification_format {
    type: string
    sql: ${TABLE}.notification_format ;;
    description: "does the user want the daily digest or not"
  }

  dimension: group_template_description {
    type: string
    sql: ${TABLE}.group_template_description ;;
    description: "description of the group template"
  }

  dimension: group_template_permission {
    type: string
    sql: ${TABLE}.group_template_permission ;;
    description: "who has permission to use the group template"
  }

  dimension: group_template_title {
    type: string
    sql: ${TABLE}.group_template_title ;;
    description: "title of the group template"
  }

  dimension: daily_digest_hour {
    type: number
    sql: ${TABLE}.daily_digest_hour ;;
    description: "when did the user choose to receive its emails"
  }

  dimension: is_group_template_hidden {
    type: yesno
    sql: ${TABLE}.is_group_template_hidden ;;
    description: "is the group template hidden from creation"
  }

  dimension: is_opt_out {
    type: yesno
    sql: ${TABLE}.is_opt_out ;;
    description: "Whether the user has opted out of this particulate email group"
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

  dimension_group: deleted_at {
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
    sql: ${TABLE}.deleted_at ;;
    description: "timestamp for record deletion"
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
