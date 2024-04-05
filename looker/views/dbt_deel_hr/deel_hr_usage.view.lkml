view: deel_hr_usage {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_hr.deel_hr_usage
    -- if prod -- analytics.dbt_deel_hr.deel_hr_usage
    ;;

  dimension: snapshot_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."SNAPSHOT_ID" ;;
  }

  dimension: active_count {
    type: number
    sql: ${TABLE}."ACTIVE_COUNT" ;;
  }

  dimension: hiring_count {
    type: number
    sql: ${TABLE}."HIRING_COUNT" ;;
  }

  dimension: offboarding_count {
    type: number
    sql: ${TABLE}."OFFBOARDING_COUNT" ;;
  }

  dimension: onboarding_count {
    type: number
    sql: ${TABLE}."ONBOARDING_COUNT" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension_group: snapshot {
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
    sql: ${TABLE}."SNAPSHOT_DATE" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
