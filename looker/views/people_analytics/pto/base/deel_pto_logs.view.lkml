view: deel_pto_logs {
  sql_table_name: 
   -- if dev -- dev_people_analytics.dbt_deel_pto.deel_pto_logs
   -- if prod -- people_analytics.dbt_deel_pto.deel_pto_logs
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'MARLON_MORO' ;;
## Created date:08/20/24;;
## Updated date:08/30/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: engage_ninja_pto_day_id {
    type: number
    sql: ${TABLE}.engage_ninja_pto_day_id ;;
    description: "ID related to the day"
  }

  dimension: engage_ninja_profile_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.engage_ninja_profile_id ;;
    description: "ID related to the engage ninja profile"
  }

  dimension: engage_ninja_pto_request_id {
    type: number
    sql: ${TABLE}.engage_ninja_pto_request_id ;;
    description: "ID related to the PTO request"
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}.profile_id ;;
    description: "Related id to profile table"
  }

  dimension: worker_deel_email {
    type: string
    sql: ${TABLE}.worker_deel_email ;;
    description: "The worker email"
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "Name of the OOO type"
  }

  dimension: is_public_holiday {
    type: yesno
    sql: ${TABLE}.is_public_holiday ;;
    description: "Boolean for if OOO type is a public holiday type"
  }

  dimension: is_pto {
    type: yesno
    sql: ${TABLE}.is_pto ;;
    description: "Boolean for if OOO type is PTO"
  }

  dimension_group: pto_date {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}.pto_date ;;
    description: "Date of PTO"
  }

  dimension: day_name {
    type: string
    sql: ${TABLE}.day_name ;;
    description: ""
  }

  dimension: hours {
    type: number
    sql: ${TABLE}.hours ;;
    description: "Number of hours for each day"
  }

  dimension: local_timezone {
    type: string
    sql: ${TABLE}.local_timezone ;;
    description: "Local timezone of PTO request"
  }
  measure: count {
    type: count
    drill_fields: [name]
  }
#}

}
