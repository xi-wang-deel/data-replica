view: dim_shareholders {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.dim_shareholders
    -- if prod -- analytics.dbt_postgres_rds.dim_shareholders
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:10/12/23;;
## Updated date:10/12/23;;
## Description:Table that stores shareholders verification data;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [shareholder_id,
    type,
    kyc_status,
    is_verified,
    kyc_status
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: shareholder_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.shareholder_id ;;
    description: "The shareholder unique identifier"
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}.identity_profile_id ;;
    description: "The shareholder profile id"
  }

  dimension_group: profile_created_at {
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
    sql: ${TABLE}.profile_created_at ;;
    description: "The date time the shareholder profile was created"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "If the shareholder is an individual or a company"
  }

  dimension: kyc_status {
    type: string
    sql: ${TABLE}.kyc_status ;;
    description: "Verification status for this shareholder"
  }

  dimension: is_verified {
    type: yesno
    sql: ${TABLE}.is_verified ;;
    description: "Has the shareholder been verified by the fincrime team"
  }

  dimension: is_blocked {
    type: yesno
    sql: ${TABLE}.is_blocked ;;
    description: "Has the shareholder been blocked from the platform"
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

#}

}
