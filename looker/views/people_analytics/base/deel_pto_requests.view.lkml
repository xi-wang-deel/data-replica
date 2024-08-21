view: deel_pto_requests {
  sql_table_name: 
   -- if dev -- people_dev_analytics.dbt_deel_pto.deel_pto_requests
   -- if prod -- people_analytics.dbt_deel_pto.deel_pto_requests
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'MARLON_MORO' ;;
## Created date:08/20/24;;
## Updated date:08/20/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: deel_pto_request_id {
    primary_key: yes
    type: number
    sql: ${TABLE}.deel_pto_request_id ;;
    description: "ID related to the PTO request"
  }

  dimension: requestor_profile_id {
    type: number
    sql: ${TABLE}.requestor_profile_id ;;
    description: "The profile id of the person requesting the PTO"
  }

  dimension: approver_profile_id {
    type: number
    sql: ${TABLE}.approver_profile_id ;;
    description: "The profile id of the person approving the PTO"
  }

  dimension: original_approver_profile_id {
    type: number
    sql: ${TABLE}.original_approver_profile_id ;;
    description: "The profile id of the person originally approving the PTO"
  }

  dimension: deel_work_email {
    type: string
    sql: ${TABLE}.deel_work_email ;;
    description: "The Deel work email"
  }

  dimension: pto_type {
    type: string
    sql: ${TABLE}.pto_type ;;
    description: "Name of the OOO type"
  }

  dimension: leave_reason {
    type: string
    sql: ${TABLE}.leave_reason ;;
    description: "Leave reason of PTO request"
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

  dimension: pto_status {
    type: string
    sql: ${TABLE}.pto_status ;;
    description: "Status of PTO request"
  }
  dimension_group: start_date {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."start_date" ;;
    description: "Start date of request"
  }

  dimension_group: end_date {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."end_date" ;;
    description: "End date of request"
  }

  dimension_group: returned_early_on_date {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}.returned_early_on_date ;;
    description: "Date for when requester returned early"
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
    description: "Timestamp for record creation"
  }

  measure: count {
    type: count
    drill_fields: [deel_pto_request_id]
  }

#}

}
