view: fact_mobility_shipped_cases {
  sql_table_name:
   -- if dev -- dev_analytics.mobility.fact_mobility_shipped_cases
   -- if prod -- analytics.mobility.fact_mobility_shipped_cases
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:04/02/25;;
## Updated date:04/02/25;;
## Description:'Table for managing who shipped immigration cases as well as the time they were submitted';;

#}

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [case_id,
      process_id,
      shipped_at_date,
      has_rfe,
      shipped_by]
  }

##################
#---DIMENSIONS---#
##################

#{

  dimension: case_shipment_id {
    type: string
    sql: ${TABLE}.case_shipment_id ;;
    primary_key: yes
    description: "Unique ID for the record"
  }

  dimension: case_id {
    type: string
    sql: ${TABLE}.case_id ;;
    description: "Unique ID for the record"
  }

  dimension: process_id {
    type: string
    sql: ${TABLE}.process_id ;;
    description: "Unique ID for the record"
  }

  dimension_group: shipped_at {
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
    sql: ${TABLE}.shipped_at ;;
    description: "The timestamp at which the case was moved to APPLICATION SHIPPED or APPLICATION SHIPPING status"
  }

  dimension: has_rfe {
    type: yesno
    sql: ${TABLE}.has_rfe ;;
    description: "Boolean for the process having US request for evidence"
  }

  dimension: shipped_by {
    type: string
    sql: ${TABLE}.shipped_by ;;
    description: "Who was the paralegal agent that shipped the case"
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
