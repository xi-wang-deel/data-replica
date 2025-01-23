view: dim_snowflake_users {
  sql_table_name:
   -- if dev -- dev_analytics.data_internal.dim_snowflake_users
   -- if prod -- analytics.data_internal.dim_snowflake_users
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JUAN_DOMINGOS' ;;
## Created date:11/28/24;;
## Updated date:11/28/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      snowflake_username,
      deel_work_email,
      job_title,
      department,
      disabled,
      last_success_login,
      is_service_user,
      query_last_3m
    ]
  }

#}


##################
#---DIMENSIONS---#
##################

#{

  dimension: snowflake_username {
    type: string
    sql: ${TABLE}.snowflake_username ;;
    description: "The user who issued the query."
  }

  dimension: deel_work_email {
    type: string
    sql: ${TABLE}.deel_work_email ;;
    description: "The email for internal employees within the Deel platform"
  }

  dimension: org_chart_name {
    type: string
    sql: ${TABLE}.org_chart_name ;;
    description: "The name of the internal employee within the Deel Platform,"
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: "The job title of the internal employee within the Deel Platform"
  }

  dimension: department {
    type: string
    sql: ${TABLE}.department ;;
    description: "The department of the internal employee within the Deel Platform"
  }

  dimension: default_warehouse {
    type: string
    sql: ${TABLE}.default_warehouse ;;
    description: "The default warehouse set for the Snowflake User"
  }

  dimension: default_role {
    type: string
    sql: ${TABLE}.default_role ;;
    description: "The default role for the Snowflake user"
  }

  dimension: disabled {
    type: string
    sql: ${TABLE}.disabled ;;
    description: "Returns TRUE if the Snowflake user is disabled, meaning they are not actively used and do not count towards our Snowflake costs"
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
    description: "The timestamp for when the Snowflake user was created in our database"
  }

  dimension: last_success_login {
    type: string
    sql: ${TABLE}.last_success_login ;;
    description: "The timestamp for the last instance that the Snowflake user signed into the platform"
  }

  dimension: is_service_user {
    type: yesno
    sql: ${TABLE}.is_service_user ;;
    description: "This is a manual label that we apply to mark a user as a service account. This is accomplished by flagging any user with no email or an email of 'deel_data@letsdeel.com'"
  }

  dimension: query_last_3m {
    type: number
    sql: ${TABLE}.query_last_3m ;;
    description: ""
  }

#}

##################
#---MEASURES---#
##################

#{

  measure: count_users {
    group_label: "User Metrics"
    hidden: no
    type: count
  }

#}

}
