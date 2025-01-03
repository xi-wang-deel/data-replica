view: dim_admin_profiles {
  sql_table_name:
   -- if dev -- dev_analytics.ops.dim_admin_profiles
   -- if prod -- analytics.ops.dim_admin_profiles
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LUIZ_BRITO' ;;
## Created date:01/02/25;;
## Updated date:01/02/25;;
## Description:'View stores all profiles from admin';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: admin_profile_id {
    type: string
    sql: ${TABLE}.admin_profile_id ;;
    primary_key: yes
    description: "Unique ID of the profile in admin"
  }

  dimension: user_id {
    type: string
    sql: ${TABLE}.user_id ;;
    description: "Unique ID of the user linked to the admin profile"
  }

  dimension: admin_profile_full_name {
    type: string
    sql: ${TABLE}.admin_profile_full_name ;;
    description: "Full name of the admin profile"
  }

  dimension: admin_profile_email {
    type: string
    sql: ${TABLE}.admin_profile_email ;;
    description: "Deel email of the admin profile"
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
    description: "Timestamp when the admin profile was created"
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
    description: "Timestamp when the admin profile was updated"
  }

#}

}
