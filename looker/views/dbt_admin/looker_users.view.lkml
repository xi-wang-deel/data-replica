view: looker_users {
  sql_table_name: dbt_admin.looker_users ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'TREVOR_PAHIGIAN' ;;
## Created date:11/06/23;;
## Updated date:11/06/23;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      user_id,
      first_name,
      last_name,
      email,
      job_title,
      department,
      team,
      subteam,
      highest_value_role_name,
      highest_value_role_price,
      highest_value_role_price_annualized,
      last_login_date
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: user_id {
    group_label: "User Dimensions"
    type: number
    sql: ${TABLE}.user_id ;;
    description: "Looker user ID"
  }

  dimension: first_name {
    group_label: "User Dimensions"
    type: string
    sql: ${TABLE}.first_name ;;
    description: "First name of the Looker user"
  }

  dimension: last_name {
    group_label: "User Dimensions"
    type: string
    sql: ${TABLE}.last_name ;;
    description: "Last name of the Looker user"
  }

  dimension: email {
    group_label: "User Dimensions"
    type: string
    sql: ${TABLE}.email ;;
    description: "Email associated to the Looker user's account"
  }

  dimension: job_title {
    group_label: "User Dimensions"
    type: string
    sql: ${TABLE}.job_title ;;
    description: "Job title for the Looker user"
  }

  dimension: department {
    group_label: "User Dimensions"
    type: string
    sql: ${TABLE}.department ;;
    description: "Department for the Looker user"
  }

  dimension: team {
    group_label: "User Dimensions"
    type: string
    sql: ${TABLE}.team ;;
    description: "Team for the Looker user"
  }

  dimension: subteam {
    group_label: "User Dimensions"
    type: string
    sql: ${TABLE}.subteam ;;
    description: "Sub team for the Looker user"
  }

  dimension: last_login_method {
    group_label: "Login Dimensions"
    type: string
    sql: ${TABLE}.last_login_method ;;
    description: ""
  }

  dimension: current_session_login_method {
    group_label: "Login Dimensions"
    type: string
    sql: ${TABLE}.current_session_login_method ;;
    description: ""
  }

  dimension: highest_value_role_name {
    group_label: "Role Dimensions"
    type: string
    sql: ${TABLE}.highest_value_role_name ;;
    description: "Role name for the highest priced role that the user is assigned"
  }

  dimension: highest_value_role_price {
    group_label: "Role Dimensions"
    type: number
    sql: ${TABLE}.highest_value_role_price ;;
    value_format: "$0.00"
    description: "Price of the most expensive role the user is assigned"
  }

  dimension: highest_value_role_price_annualized {
    group_label: "Role Dimensions"
    type: number
    sql: ${highest_value_role_price} * 12 ;;
    value_format: "$0.00"
    description: "Price of the most expensive role the user is assigned, multiplied by 12"
  }

  dimension: is_embedded_user {
    group_label: "User Dimensions"
    type: yesno
    sql: ${TABLE}.is_embedded_user ;;
    description: "Returns TRUE if user has a first name of Embed of a last name of User"
  }

  dimension: is_disabled {
    group_label: "User Dimensions"
    type: yesno
    sql: ${TABLE}.is_disabled ;;
    description: "Returns TRUE if the Looker user is disabled"
  }

  dimension: is_mgmt {
    group_label: "User Dimensions"
    type: yesno
    sql: ${TABLE}.is_mgmt ;;
    description: "Returns TRUE if the Looker user is in a management role"
  }

  dimension: has_api_credentials {
    group_label: "User Dimensions"
    type: yesno
    sql: ${TABLE}.has_api_credentials ;;
    description: ""
  }

  dimension: is_presumed_looker_employee {
    group_label: "User Dimensions"
    type: yesno
    sql: ${TABLE}.is_presumed_looker_employee ;;
    description: ""
  }

  dimension: is_verified_looker_employee {
    group_label: "User Dimensions"
    type: yesno
    sql: ${TABLE}.is_verified_looker_employee ;;
    description: ""
  }

  dimension: last_login_date {
    group_label: "Login Dimensions"
    type: date
    sql: ${TABLE}.last_login_date ;;
    description: ""
  }

  dimension: current_session_created_at {
    group_label: "Login Dimensions"
    type: date_time
    sql: ${TABLE}.current_session_created_at ;;
    description: ""
  }

  dimension: current_session_expires_at {
    group_label: "Login Dimensions"
    type: date_time
    sql: ${TABLE}.current_session_expires_at ;;
    description: ""
  }

  dimension: last_updated_at {
    group_label: "User Dimensions"
    type: date_time
    sql: ${TABLE}.last_updated_at ;;
    description: ""
  }

  dimension: role_ids {
    group_label: "Role Dimensions"
    type: string
    sql: ${TABLE}.role_ids ;;
    description: "Array of currently assigned roles for the user"
  }

  dimension: group_ids {
    group_label: "Group Dimensions"
    type: string
    sql: ${TABLE}.group_ids ;;
    description: "Array of currently assigned groups for the user"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_users {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

  measure: sum_role_price {
    type: sum
    value_format: "$0.00"
    sql: ${TABLE}.highest_value_role_price ;;
    description: "Sum of the price of the most expensive role per user"
    drill_fields: [detail*]
  }

  measure: sum_role_price_annualized {
    type: sum
    value_format: "$0.00"
    sql: ${highest_value_role_price_annualized} ;;
    description: "Sum of the price of the most expensive role per user, muliplied by 12"
    drill_fields: [detail*]
  }

#}

}
