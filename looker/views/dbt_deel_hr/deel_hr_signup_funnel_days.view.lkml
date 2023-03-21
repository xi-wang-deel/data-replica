view: deel_hr_signup_funnel_days {
  sql_table_name: "DBT_DEEL_HR"."DEEL_HR_SIGNUP_FUNNEL_DAYS"
    ;;

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension_group: demo_booked_date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."DEMO_BOOKED_DATE" ;;
  }

  dimension_group: demo_completed_date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."DEMO_COMPLETED_DATE" ;;
  }

  dimension_group: first_employee_added_date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_EMPLOYEE_ADDED_DATE" ;;
  }

  dimension_group: second_employee_added_date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."SECOND_EMPLOYEE_ADDED_DATE" ;;
  }

  dimension_group: opportunity_lost_date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."OPPORTUNITY_LOST_DATE" ;;
  }

  dimension_group: opportunity_won_date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."OPPORTUNITY_WON_DATE" ;;
  }

  dimension_group: deel_hr_enabled_date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."DEEL_HR_ENABLED_DATE" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }

  measure: days_between_demo_booked_dhr_enabled {
    type: number
    sql: datediff(day, ${demo_booked_date}, ${deel_hr_enabled_date});;
  }

  measure: days_between_demo_completed_dhr_enabled {
    type: number
    sql: datediff(day, ${demo_completed_date}, ${deel_hr_enabled_date});;
  }

  measure: days_between_first_employee_added_dhr_enabled {
    type: number
    sql: datediff(day, ${first_employee_added_date}, ${deel_hr_enabled_date});;
  }

  measure: days_between_second_employee_added_dhr_enabled {
    type: number
    sql: datediff(day, ${second_employee_added_date}, ${deel_hr_enabled_date});;
  }

  measure: days_between_opportunity_won_added_dhr_enabled {
    type: number
    sql: datediff(day, ${opportunity_won_date}, ${deel_hr_enabled_date});;
  }

}
