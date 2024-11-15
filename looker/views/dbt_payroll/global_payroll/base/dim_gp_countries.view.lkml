view: dim_gp_countries {
  sql_table_name:
    -- if dev -- dev_analytics.payroll.dim_gp_countries
    -- if prod -- analytics.payroll.dim_gp_countries
    ;;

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
    fields: [ country_name, gp_country_status, gp_enabled_at_date
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: alpha_2 {
    type: string
    hidden: yes
    sql: ${TABLE}.alpha_2 ;;
    description: "Unique key"
  }

  dimension: country_name {
    type: string
    sql: ${TABLE}.country_name ;;
    description: "Common name of country"
  }

  dimension: gp_country_status {
    type: string
    sql: ${TABLE}.gp_country_status ;;
    description: "Indicates whether GP is enabled in this country"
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
    description: "Timestamp for when GP was enabled"
  }

  dimension: is_payspace_activated {
    type: string
    sql: ${TABLE}.is_payspace_activated ;;
    description: "Indicates whether Payspace engine activated in coutry or not"
  }

  dimension: first_payspace_cycle_start_date {
    type: string
    sql: ${TABLE}.first_payspace_cycle_start_date ;;
    description: "Date of the first payroll cycle with payspace integration"
  }

  dimension: last_payspace_cycle_start_date {
    type: string
    sql: ${TABLE}.last_payspace_cycle_start_date ;;
    description: "Date of the last payroll cycle with payspace integration"
  }

  dimension: count_payspace_payroll_cycles {
    type: number
    hidden: yes
    sql: ${TABLE}.count_payspace_payroll_cycles ;;
    description: "Number of payroll cycles with payspace integration"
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

  measure: count_payspace_cycles {
    hidden: no
    type: sum
    sql: ${count_payspace_payroll_cycles}} ;;
  }

#}

}
