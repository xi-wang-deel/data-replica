view: dim_hris_organization_users {
  sql_table_name:
    -- if dev -- dev_analytics.core.dim_hris_organization_users
    -- if prod -- analytics.core.dim_hris_organization_users
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:03/24/25;;
## Updated date:03/24/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: hris_organization_user_id {
    type: string
    sql: ${TABLE}.hris_organization_user_id ;;
    description: "HRIS organization ID of the user"
  }

  dimension: last_user_id {
    type: number
    sql: ${TABLE}.last_user_id ;;
    description: "HRIS organization ID of the last user"
  }

  dimension: hris_profile_id {
    type: number
    sql: ${TABLE}.hris_profile_id ;;
    description: "HRIS organization ID of the hris profile"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "HRIS organization ID of the organization"
  }

  dimension: last_hris_profile_id {
    type: number
    sql: ${TABLE}.last_hris_profile_id ;;
    description: "HRIS organization ID of the last hris profile"
  }

  dimension: user_id {
    type: number
    sql: ${TABLE}.user_id ;;
    description: "HRIS organization ID of the user"
  }

  dimension: last_profile_id {
    type: number
    sql: ${TABLE}.last_profile_id ;;
    description: "The HRIS organization ID of the last profile"
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}.profile_id ;;
    description: "The HRIS organization ID of the profile"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "The type of worker"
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
    description: "HRIS organization last updated timestamp"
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
    description: "HRIS organization created timestamp"
  }

  dimension_group: deactivated_at {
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
    sql: ${TABLE}.deactivated_at ;;
    description: "HRIS organization deactivated timestamp"
  }

##################
#---MEASURES---#
##################

  measure: count_hris_organization_users {
    type: count_distinct
    sql: ${TABLE}.hris_organization_user_id ;;
    description: "Count of HRIS organization user IDs"
  }

  measure: count_hris_profiles {
    type: count_distinct
    sql: ${TABLE}.hris_profile_id ;;
    description: "Count of HRIS profiles"
  }

  measure: count_users {
    type: count_distinct
    sql: ${TABLE}.user_id ;;
    description: "Count of HRIS users"
  }

#}

}
