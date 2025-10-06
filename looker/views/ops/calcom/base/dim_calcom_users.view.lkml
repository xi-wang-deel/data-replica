view: dim_calcom_users {
  sql_table_name:
   -- if dev -- dev_analytics.ops.dim_calcom_users
   -- if prod -- analytics.ops.dim_calcom_users
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'IGNACIO_CHAIA' ;;
## Created date:12/17/24;;
## Updated date:12/17/24;;
## Description:'User dimension table providing detailed user information, including profile and organizational details.'

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: calcom_user_id {
    label: "Calcom User ID"
    group_label: "1 - User Information"
    type: number
    sql: ${TABLE}.calcom_user_id ;;
    description: "The unique identifier for the user in Calcom."
  }

  dimension: username {
    label: "Username"
    group_label: "1 - User Information"
    type: string
    sql: ${TABLE}.username ;;
    description: "The display name of the user."
  }

  dimension: email {
    label: "Email Address"
    group_label: "1 - User Information"
    type: string
    sql: ${TABLE}.email ;;
    description: "The email address of the user."
  }

  dimension: bio {
    label: "User Bio"
    group_label: "1 - User Information"
    type: string
    sql: ${TABLE}.bio ;;
    description: "A brief bio or description for the user."
  }

  dimension: user_timezone {
    label: "User Timezone"
    group_label: "1 - User Information"
    type: string
    sql: ${TABLE}.user_timezone ;;
    description: "The time zone of the user."
  }

  dimension: user_department {
    label: "User Department"
    group_label: "2 - Organizational Details"
    type: string
    sql: ${TABLE}.user_department ;;
    description: "The department to which the user belongs, as defined in Deel."
  }

  dimension: user_direct_manager_email {
    label: "Manager Email"
    group_label: "2 - Organizational Details"
    type: string
    sql: ${TABLE}.user_direct_manager_email ;;
    description: "Email address of the user's direct manager."
  }

  dimension: user_direct_manager_name {
    label: "Manager Name"
    group_label: "2 - Organizational Details"
    type: string
    sql: ${TABLE}.user_direct_manager_name ;;
    description: "Full name of the user's direct manager."
  }

  dimension: user_created_date {
    label: "Account Created Date"
    group_label: "1 - User Information"
    type: date
    sql: ${TABLE}.user_created_date ;;
    description: "The date when the user's account was created."
  }

#}

}
