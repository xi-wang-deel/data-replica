view: deel_hr_signup_funnel_days {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_hr.deel_hr_signup_funnel_days
    -- if prod -- analytics.dbt_deel_hr.deel_hr_signup_funnel_days
    ;;

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension_group: demo_booked {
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

  dimension_group: demo_completed {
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

  dimension_group: first_employee_added {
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

  dimension_group: second_employee_added {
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

  dimension_group: opportunity_lost {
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

  dimension_group: opportunity_won {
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

  dimension_group: deel_hr_enabled {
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

  dimension: days_between_demo_completed_dhr_enabled {
    type: number
    sql: datediff(day, ${demo_completed_date}, ${deel_hr_enabled_date});;
  }

  ###############
  # MEASURES
  ###############

  measure: count {
    type: count
    drill_fields: []
  }

  measure: count_non_enabled_orgs {
    type: sum
    sql: case when ${days_between_demo_completed_dhr_enabled} is null or ${days_between_demo_completed_dhr_enabled} > 7 then 1 else 0 end;;
  }

  measure: avg_days_between_demo_booked_dhr_enabled {
    type: average
    sql: datediff(day, ${demo_booked_date}, ${deel_hr_enabled_date});;
  }

  measure: avg_days_between_demo_completed_dhr_enabled {
    type: average
    sql: datediff(day, ${demo_completed_date}, ${deel_hr_enabled_date});;
  }

  measure: avg_days_between_first_employee_added_dhr_enabled {
    type: average
    sql: datediff(day, ${deel_hr_enabled_date}, ${first_employee_added_date});;
  }

  measure: avg_days_between_second_employee_added_dhr_enabled {
    type: average
    sql: datediff(day, ${deel_hr_enabled_date}, ${second_employee_added_date});;
  }

  measure: avg_days_between_opportunity_won_added_dhr_enabled {
    type: average
    sql: datediff(day, ${deel_hr_enabled_date}, ${opportunity_won_date});;
  }

  measure: avg_days_between_first_and_second_employee_added {
    type: average
    sql: datediff(day, ${first_employee_added_date}, ${second_employee_added_date});;
  }
}
