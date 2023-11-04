view: dim_gp_countries {
  sql_table_name: dbt_payroll.dim_gp_countries ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ELIJAH_EVANS' ;;
## Created date:11/03/23;;
## Updated date:11/03/23;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: alpha_2 {
    type: string
    sql: ${TABLE}.alpha_2 ;;
    description: "Unique key"
  }

  dimension: country_name {
    type: string
    sql: ${TABLE}.country_name ;;
    description: ""
  }

  dimension: gp_status {
    type: string
    sql: ${TABLE}.gp_status ;;
    description: ""
  }

  dimension_group: gp_enabled_at {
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
    sql: ${TABLE}.gp_enabled_at ;;
    description: ""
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
