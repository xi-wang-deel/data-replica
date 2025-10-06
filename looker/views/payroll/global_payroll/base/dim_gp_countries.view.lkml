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
    map_layer_name: countries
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
    type: yesno
    sql: ${TABLE}.is_payspace_actived ;;
    description: "Indicates whether Payspace engine activated in coutry or not"
  }

  dimension_group: first_payspace_cycle_start_date {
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
    sql: ${TABLE}.first_payspace_cycle_start_date ;;
    description: "Date of the first payroll cycle with payspace integration"
  }

  dimension_group: last_payspace_cycle_start_date {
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
    sql: ${TABLE}.last_payspace_cycle_start_date ;;
    description: "Date of the last payroll cycle with payspace integration"
  }

  dimension: count_payspace_payroll_cycles {
    type: number
    hidden: yes
    sql: ${TABLE}.count_payspace_payroll_cycles ;;
    description: "Number of payroll cycles with payspace integration"
  }

  dimension: has_payspace_presence {
    type: yesno
    sql: ${TABLE}.has_payspace_presence ;;
    description: "Number of payroll cycles with payspace integration"
  }

  dimension: payspace_integration_stage {
    type: number
    sql: case when ${TABLE}.is_payspace_actived = true then 2
      when  ${TABLE}.has_payspace_presence = true then 1 else 0 end;;
    description: "0 - no payspace in the country, 1 - payspace present in the country, 2 - there is at leadt one payroll cycle with payspace integration in the country"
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
