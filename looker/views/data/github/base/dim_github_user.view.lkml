view: dim_github_user {
  view_label: "Users"
  sql_table_name: 
   -- if dev -- dev_analytics.data_internal.dim_github_user
   -- if prod -- analytics.data_internal.dim_github_user
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'SIMON_CHAMI' ;;
## Created date:08/07/25;;
## Updated date:08/07/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: user_id {
    type: number
    sql: ${TABLE}.user_id ;;
    description: "The unique identifier for the GitHub user."
  }

  dimension: user_login {
    type: string
    sql: ${TABLE}.user_login ;;
    description: "The GitHub username or login handle."
  }

  dimension: user_type {
    type: string
    sql: ${TABLE}.user_type ;;
    description: "Indicates the type of GitHub user (e.g., User, Organization)."
  }

  dimension: user_name {
    type: string
    sql: ${TABLE}.user_name ;;
    description: "The full name of the GitHub user."
  }

  dimension: user_email {
    type: string
    sql: ${TABLE}.user_email ;;
    description: "resolved work email: direct from github user_email when available and ends with @Deel.com,
          otherwise inferred from login pattern name-surname-deel -> name.surname@deel.com
  "
  }

  dimension: user_team {
    type: string
    sql: ${TABLE}.user_team ;;
    description: "Team the user belongs to, derived from the Google Sheets team mapping.
"
  }

  dimension: user_department {
    type: string
    sql: ${TABLE}.user_department ;;
    description: "The worker department"
  }

  dimension: user_job_title {
    type: string
    sql: ${TABLE}.user_job_title ;;
    description: "Employment job title"
  }

  dimension: is_worker_active {
    type: yesno
    sql: ${TABLE}.is_worker_active ;;
    description: "Boolean indicating if the worker is active. Checks if they have already started and didn't terminate yet."
  }

  dimension_group: user_created_at {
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
    sql: ${TABLE}.user_created_at ;;
    description: "Timestamp marking when the user's profile was created on GitHub."
  }

  dimension_group: user_updated_at {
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
    sql: ${TABLE}.user_updated_at ;;
    description: "Timestamp indicating the last time the user's profile was updated."
  }

#}

}
