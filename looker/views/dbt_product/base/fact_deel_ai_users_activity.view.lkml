view: fact_deel_ai_users_activity {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_ai.fact_deel_ai_users_activity
    -- if prod -- analytics.dbt_deel_ai.fact_deel_ai_users_activity
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'KADIR_SENKAYA' ;;
## Created date:01/03/24;;
## Updated date:01/03/24;;
## Description:None;;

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

  dimension: pk {
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.date_day ;;
    description: "primary key"
  }

  dimension: date_day {
    type: date
    sql: ${TABLE}.date_day ;;
    description: "Day of the date."
  }

  dimension_group: date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.date_day ;;
  }

  dimension: user_id {
    type: number
    sql: ${TABLE}.user_id ;;
    description: "Reference to the user id."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Id of the organization."
  }

  dimension: user_category {
    type: string
    sql: ${TABLE}.user_category ;;
    description: "User category who initiated the conversation. // client, employee, internal, unknown (profile_type was added in Feb 2024 and there were no values before that. Unknown refers to a deel user could be an employee or client)"
  }

  dimension: worker_type {
    type: string
    sql: ${TABLE}.worker_type ;;
    description: "Type of the worker associated with the user profile."
  }

  dimension: is_active_today {
    type: yesno
    sql: ${TABLE}.is_active_today ;;
    description: "Flag whether this user was active on a given day."
  }

  dimension: is_active_l7_days {
    type: yesno
    sql: ${TABLE}.is_active_l7_days ;;
    description: "Flag whether this user was active within the last 7 days."
  }

  dimension: is_active_l14_days {
    type: yesno
    sql: ${TABLE}.is_active_l14_days ;;
    description: "Flag whether this user was active within the last 14 days."
  }

  dimension: is_active_l30_days {
    type: yesno
    sql: ${TABLE}.is_active_l30_days ;;
    description: "Flag whether this user was active within the last 30 days."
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

  measure: count_users {
    hidden: no
    type: count_distinct
    drill_fields: [detail*]
    sql: ${user_id} ;;
    description: "Count of users."
  }

  measure: count_organizations {
    hidden: no
    type: count_distinct
    drill_fields: [detail*]
    sql: ${organization_id} ;;
    description: "Count of organizations."
  }

#}

}
