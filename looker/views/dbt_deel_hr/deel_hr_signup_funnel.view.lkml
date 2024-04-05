view: deel_hr_signup_funnel {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_hr.deel_hr_signup_funnel
    -- if prod -- analytics.dbt_deel_hr.deel_hr_signup_funnel
    ;;

  dimension: ct_deel_hr_enabled_orgs {
    type: number
    sql: ${TABLE}."CT_DEEL_HR_ENABLED_ORGS" ;;
  }

  dimension: ct_deel_hr_enabled_tfour_orgs {
    type: number
    sql: ${TABLE}."CT_DEEL_HR_ENABLED_TFOUR_ORGS" ;;
  }

  dimension: ct_deel_hr_enabled_non_tfour_orgs {
    type: number
    sql:${TABLE}."CT_DEEL_HR_ENABLED_ORGS" - ${TABLE}."CT_DEEL_HR_ENABLED_TFOUR_ORGS" ;;
  }

  dimension: ct_demos_booked {
    type: number
    sql: ${TABLE}."CT_DEMOS_BOOKED" ;;
  }

  dimension: ct_orgs_demos_taken_place {
    type: number
    sql: ${TABLE}."CT_ORGS_DEMOS_TAKEN_PLACE" ;;
  }

  dimension: ct_orgs_first_employee {
    type: number
    sql: ${TABLE}."CT_ORGS_FIRST_EMPLOYEE" ;;
  }

  dimension: ct_tfour_orgs_first_employee {
    type: number
    sql: ${TABLE}."CT_TFOUR_ORGS_FIRST_EMPLOYEE" ;;
  }

  dimension: ct_non_tfour_orgs_first_employee {
    type: number
    sql: ${TABLE}."CT_ORGS_FIRST_EMPLOYEE" - ${TABLE}."CT_TFOUR_ORGS_FIRST_EMPLOYEE" ;;
  }

  dimension: ct_orgs_opportunities_lost {
    type: number
    sql: ${TABLE}."CT_ORGS_OPPORTUNITIES_LOST" ;;
  }

  dimension: ct_orgs_opportunities_won {
    type: number
    sql: ${TABLE}."CT_ORGS_OPPORTUNITIES_WON" ;;
  }

  dimension: ct_orgs_second_employee {
    type: number
    sql: ${TABLE}."CT_ORGS_SECOND_EMPLOYEE" ;;
  }

  dimension: ct_tfour_orgs_second_employee {
    type: number
    sql: ${TABLE}."CT_TFOUR_ORGS_SECOND_EMPLOYEE" ;;
  }

  dimension: ct_non_tfour_orgs_second_employee {
    type: number
    sql: ${TABLE}."CT_ORGS_SECOND_EMPLOYEE" - ${TABLE}."CT_TFOUR_ORGS_SECOND_EMPLOYEE" ;;
  }

  dimension_group: date {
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
    sql: ${TABLE}."DATE" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }

  measure: sum_orgs_demos_booked {
    type: sum
    sql: ${ct_demos_booked};;
  }

  measure: sum_demos_taken_place {
    type: sum
    sql: ${ct_orgs_demos_taken_place} ;;
  }

  measure: sum_orgs_first_employee_added {
    type: sum
    sql: ${ct_orgs_first_employee} ;;
  }

  measure: sum_tfour_orgs_first_employee_added {
    type: sum
    sql: ${ct_tfour_orgs_first_employee} ;;
  }

  measure: sum_non_tfour_orgs_first_employee_added {
    type: sum
    sql: ${ct_non_tfour_orgs_first_employee} ;;
  }

  measure: sum_orgs_second_employee_added {
    type: sum
    sql: ${ct_orgs_second_employee} ;;
  }

  measure: sum_tfour_orgs_second_employee_added {
    type: sum
    sql: ${ct_tfour_orgs_second_employee} ;;
  }

  measure: sum_non_tfour_orgs_second_employee_added {
    type: sum
    sql: ${ct_non_tfour_orgs_second_employee} ;;
  }

  measure: sum_orgs_opportunities_won {
    type: sum
    sql: ${ct_orgs_opportunities_won} ;;
  }

  measure: sum_orgs_opportunities_lost {
    type: sum
    sql: ${ct_orgs_opportunities_lost} ;;
  }

  measure: sum_orgs_deel_hr_enabled {
    type: sum
    sql: ${ct_deel_hr_enabled_orgs} ;;
  }

  measure: sum_tfour_orgs_deel_hr_enabled {
    type: sum
    sql: ${ct_deel_hr_enabled_tfour_orgs} ;;
  }

  measure: sum_non_tfour_orgs_deel_hr_enabled {
    type: sum
    sql: ${ct_deel_hr_enabled_non_tfour_orgs} ;;
  }
}
