view: dim_hris_profile_demographics {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_hr.dim_hris_profile_demographics
   -- if prod -- analytics.dbt_deel_hr.dim_hris_profile_demographics
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'GUILLERMO_GARCIA' ;;
## Created date:07/10/24;;
## Updated date:07/10/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_record_id {
    type: string
    sql: ${TABLE}.unique_record_id ;;
    description: "Primary key"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID of the HRIS profile for which the demographic field was created"
  }

  dimension: demographic_option_type {
    type: string
    sql: ${TABLE}.demographic_option_type ;;
    description: "Demographic option type (gender, ethnicity, etc.) of the created demographic field."
  }

  dimension: demographic_option_name {
    type: string
    sql: ${TABLE}.demographic_option_name ;;
    description: "Demographic option value (Latino, White, etc.) of the created demographic field."
  }

  dimension: other_value {
    type: string
    sql: ${TABLE}.other_value ;;
    description: "Demographic field value for when 'other' is selected."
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
    description: ""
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
    description: ""
  }

#}

##################
#---MEASURES---#
##################

#{

  measure: count {
    hidden: no
    type: count
  }


#}

}
