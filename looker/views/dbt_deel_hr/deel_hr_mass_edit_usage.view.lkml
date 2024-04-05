view: deel_hr_mass_edit_usage {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_hr.deel_hr_mass_edit_usage
    -- if prod -- analytics.dbt_deel_hr.deel_hr_mass_edit_usage
    ;;

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CREATED_AT";;
  }
  dimension: mass_edit_request_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."MASS_EDIT_REQUEST_ID" ;;
  }
  dimension: number_of_workers {
    type: number
    sql: ${TABLE}."NUMBER_OF_WORKERS" ;;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: requester_profile_id {
    type: number
    sql: ${TABLE}."REQUESTER_PROFILE_ID" ;;
  }
  measure: count {
    type: count
  }
}
