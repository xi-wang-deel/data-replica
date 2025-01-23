view: dim_looker_users {
  sql_table_name:
    -- if dev -- dev_analytics.data_internal.dim_looker_users
    -- if prod -- analytics.data_internal.dim_looker_users
    ;;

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
      user_name,
      user_email,
      user_job_title,
      user_department,
      highest_value_role_name,
      highest_value_role_billing_group,
      highest_value_role_price,
      highest_value_role_price_annualized,
      max_login_date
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

  dimension: user_name {
    group_label: "User Dimensions"
    type: string
    sql: ${TABLE}.user_name ;;
    description: "Name for the Looker user - pulled from internal Deel Org Chart dataset"
  }

  dimension: user_email {
    group_label: "User Dimensions"
    type: string
    sql: ${TABLE}.user_email ;;
    description: "Email associated to the Looker user's account"
  }

  dimension: user_job_title {
    group_label: "User Dimensions"
    type: string
    sql: ${TABLE}.user_job_title ;;
    description: "Job title for the Looker user - pulled from internal Deel Org Chart dataset"
  }

  dimension: user_department {
    group_label: "User Dimensions"
    type: string
    sql: ${TABLE}.user_department ;;
    description: "Deel department for the Looker user - pulled from internal Deel Org Chart dataset"
  }

  dimension: manager_email {
    group_label: "User Dimensions"
    type: string
    sql: ${TABLE}.manager_email ;;
    description: "Manager email for the Looker user - pulled from internal Deel Org Chart dataset"
  }

  dimension: manager_name {
    group_label: "User Dimensions"
    type: string
    sql: ${TABLE}.manager_name ;;
    description: "Manager name for the Looker user - pulled from internal Deel Org Chart dataset"
  }

  dimension: highest_value_role_name {
    group_label: "Role Dimensions"
    type: string
    sql: ${TABLE}.highest_value_role_name ;;
    description: "Role name for the highest priced role that the user is assigned"
  }

  dimension: highest_value_role_billing_group {
    group_label: "Role Dimensions"
    type: string
    sql: ${TABLE}.highest_value_role_billing_group ;;
    description: "Role group for the highest priced role that the user is assigned"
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
    value_format_name: currency_value_format
    description: "Price of the most expensive role the user is assigned, multiplied by 12"
  }

  dimension: is_embedded_user {
    group_label: "User Dimensions"
    type: yesno
    sql: ${TABLE}.is_embedded_user ;;
    description: "Returns TRUE if the user is an embedded user and appears in the user_credential_embed table"
  }

  dimension: is_disabled {
    group_label: "User Dimensions"
    type: yesno
    sql: ${TABLE}.is_disabled ;;
    description: "Returns TRUE if the Looker user is disabled"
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

  dimension: max_login_date {
    group_label: "Login Dimensions"
    type: date
    sql: ${TABLE}.max_login_at ;;
    description: "Max timestamp from the 3 login values: google_login_at, email_login_at, saml_login_at"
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
    value_format_name: currency_value_format
    sql: ${TABLE}.highest_value_role_price ;;
    description: "Sum of the price of the most expensive role per user"
    drill_fields: [detail*]
  }

  measure: sum_role_price_annualized {
    type: sum
    value_format_name: currency_value_format
    sql: ${highest_value_role_price_annualized} ;;
    description: "Sum of the price of the most expensive role per user, muliplied by 12"
    drill_fields: [detail*]
  }

#}

}
