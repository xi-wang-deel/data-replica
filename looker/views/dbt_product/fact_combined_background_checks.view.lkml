##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:10/02/23;;
## Updated date:10/02/23;;
## Description:'Data Owner: Orest Tokovenko, Platform & HR\nSlack Channel ID: C05B5SLE8CX\nDev Owner: None\n\nA combination of manual and automated background checks and their respective statuses\n';;

view: fact_combined_background_checks {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.fact_combined_background_checks
    -- if prod -- analytics.dbt_product.fact_combined_background_checks
    ;;

#}

##################
#------SETS------#
##################

#{

set: detail {
  fields: [background_check_id,
    type]
}

#}

##################
#---DIMENSIONS---#
##################

#{

dimension: background_check_id {
  type: number
  primary_key: yes
  sql: ${TABLE}.background_check_id ;;
  description: "Unique identifier for background check"
}

dimension_group: created {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}.created_date ;;
    description: "Date in which the background check was created"
  }

dimension: status {
  type: string
  sql: ${TABLE}.status ;;
  description: "status of the background check"
}

dimension: type {
  type: string
  sql: ${TABLE}.type ;;
  description: "flag which indicates whether the background check was part done manually or automatically through Deel/Certn"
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

}

#}
