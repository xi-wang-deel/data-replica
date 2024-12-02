view: dim_snowflake_grants {
  sql_table_name:
   -- if dev -- dev_analytics.data_internal.dim_snowflake_grants
   -- if prod -- analytics.data_internal.dim_snowflake_grants
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JUAN_DOMINGOS' ;;
## Created date:11/29/24;;
## Updated date:11/29/24;;
## Description:None;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      role_name,
      role_type,
      grantee_name,
      grantee_type,
      is_grantee_disabled,
      granted_by
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: role_id {
    type: number
    sql: ${TABLE}.role_id ;;
    description: ""
  }

  dimension: role_name {
    type: string
    sql: ${TABLE}.role_name ;;
    description: ""
  }

  dimension: grantee_name {
    type: string
    sql: ${TABLE}.grantee_name ;;
    description: ""
  }

  dimension: grantee_type {
    type: string
    sql: ${TABLE}.grantee_type ;;
    description: ""
  }

  dimension: is_grantee_disabled {
    type: string
    sql: ${TABLE}.is_grantee_disabled ;;
    description: ""
  }

  dimension: role_type {
    type: string
    sql: ${TABLE}.role_type ;;
    description: ""
  }

  dimension: role_owner {
    type: string
    sql: ${TABLE}.role_owner ;;
    description: ""
  }

  dimension: granted_by {
    type: string
    sql: ${TABLE}.granted_by ;;
    description: ""
  }

  dimension_group: created_on {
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
    sql: ${TABLE}.created_on ;;
    description: ""
  }

  dimension_group: deleted_on {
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
    sql: ${TABLE}.deleted_on ;;
    description: ""
  }

  dimension_group: granted_on {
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
    sql: ${TABLE}.granted_on ;;
    description: ""
  }

#}

##################
#---MEASURES---#
##################

#{

  measure: grantee_count_distinct {
    group_label: "Snowflake Grantees count"
    hidden: no
    type: count_distinct
    sql: ${TABLE}.grantee_name ;;
    drill_fields: [detail*]
  }

#}

}
