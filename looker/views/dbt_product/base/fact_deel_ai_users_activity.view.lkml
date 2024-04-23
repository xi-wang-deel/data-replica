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
    sql: ${TABLE}.pk ;;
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

  dimension: is_retained_next_7d {
    type: yesno
    sql: ${TABLE}.is_retained_next_7d ;;
    description: "Flag whether this user has a daily activity in next 7 days after activity in current date."
  }

  dimension: is_retained_next_14d {
    type: yesno
    sql: ${TABLE}.is_retained_next_14d ;;
    description: "Flag whether this user has a daily activity in next 14 days after activity in current date."
  }

  dimension: is_retained_next_30d {
    type: yesno
    sql: ${TABLE}.is_retained_next_30d ;;
    description: "Flag whether this user has a daily activity in next 30 days after activity in current date."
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

  measure: count_l30d_active_users {
    group_label: "Active Users"
    type: count_distinct
    drill_fields: [detail*]
    filters: [is_active_l30_days: "yes"]
    sql: ${user_id} ;;
    description: "Count of users that are active last 30 days"
  }

  measure: count_l14d_active_users {
    group_label: "Active Users"
    type: count_distinct
    drill_fields: [detail*]
    filters: [is_active_l14_days: "yes"]
    sql: ${user_id} ;;
    description: "Count of users that are active last 14 days"
  }

  measure: count_l7d_active_users {
    group_label: "Active Users"
    type: count_distinct
    drill_fields: [detail*]
    filters: [is_active_l7_days: "yes"]
    sql: ${user_id} ;;
    description: "Count of users that are active last 7 days"
  }

  measure: count_distinct_active_users {
    group_label: "Active Users"
    type: count_distinct
    drill_fields: [detail*]
    filters: [is_active_today: "yes"]
    sql: ${user_id} ;;
    description: "Count of users that are active on the commencing day"
  }

  measure: count_active_users {
    group_label: "Active Users"
    type: count_distinct
    hidden: yes
    drill_fields: [detail*]
    filters: [is_active_today: "yes"]
    sql: ${pk} ;;
    description: "Count of occasions when users that are active on the commencing day"
  }

  measure: count_30d_retained_active_users {
    group_label: "Retention Metrics"
    hidden: yes
    type: count_distinct
    drill_fields: [detail*]
    filters: [is_retained_next_30d: "yes"]
    sql: ${pk} ;;
    description: "Count of occasions where users that retained within 30 days after active day"
  }

  measure: count_14d_retained_active_users {
    group_label: "Retention Metrics"
    hidden: yes
    type: count_distinct
    drill_fields: [detail*]
    filters: [is_retained_next_14d: "yes"]
    sql: ${pk} ;;
    description: "Count of occasions where users that retained within 14 days after active day"
  }

  measure: count_7d_retained_active_users {
    group_label: "Retention Metrics"
    hidden: yes
    type: count_distinct
    drill_fields: [detail*]
    filters: [is_retained_next_7d: "yes"]
    sql: ${pk} ;;
    description: "Count of occasions where users that retained within 7 days after active day"
  }

  measure: perc_30d_retained_users {
    group_label: "Retention Metrics"
    type: number
    drill_fields: [detail*]
    sql: div0(${count_30d_retained_active_users},${count_active_users}) ;;
    value_format_name: percent_1
    description: "% users that retained within 30 days after active day"
  }

  measure: perc_14d_retained_users {
    group_label: "Retention Metrics"
    type: number
    drill_fields: [detail*]
    sql: div0(${count_14d_retained_active_users},${count_active_users}) ;;
    value_format_name: percent_1
    description: "% users that retained within 14 days after active day"
  }

  measure: perc_7d_retained_users {
    group_label: "Retention Metrics"
    type: number
    drill_fields: [detail*]
    sql: div0(${count_7d_retained_active_users},${count_active_users}) ;;
    value_format_name: percent_1
    description: "% users that retained within 7 days after active day"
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
