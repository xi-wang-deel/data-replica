view: deel_pto_employee_status {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_pto.deel_pto_employee_status
    -- if prod -- analytics.dbt_deel_pto.deel_pto_employee_status
    ;;

  dimension: employee_deel_email {
    type: string
    sql: ${TABLE}."EMPLOYEE_DEEL_EMAIL" ;;
  }

  dimension_group: first_past_pto {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."FIRST_PAST_PTO_DATE" ;;
  }

  dimension_group: first_future_pto {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."FIRST_FUTURE_PTO_DATE" ;;
  }

  dimension: has_pto_in_next_5_days {
    type: yesno
    sql: ${TABLE}."HAS_PTO_IN_NEXT_5_DAYS" ;;
  }

  dimension: is_on_pto_now {
    type: yesno
    sql: ${TABLE}."IS_ON_PTO_NOW" ;;
  }

  dimension: profile_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: was_on_pto_in_past_2_days {
    type: yesno
    sql: ${TABLE}."WAS_ON_PTO_IN_PAST_2_DAYS" ;;
  }

  measure: count {
    type: count
    drill_fields: [drill_set*]
  }

  measure: count_on_pto_now {
    type: count
    filters: [is_on_pto_now: "true"]
    drill_fields: [drill_set*]
  }

  measure: count_has_pto_in_5_days {
    type: count
    filters: [has_pto_in_next_5_days: "true"]
    drill_fields: [drill_set*]
  }

  measure: count_was_on_pto_in_past_2_days {
    type: count
    filters: [was_on_pto_in_past_2_days: "true"]
    drill_fields: [drill_set*]
  }

  set: drill_set {
    fields: [profile_id, employee_deel_email, is_on_pto_now, has_pto_in_next_5_days, was_on_pto_in_past_2_days]
  }
}
