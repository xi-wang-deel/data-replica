view: fact_cdd2_checks {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.fact_cdd2_checks
    -- if prod -- analytics.dbt_postgres_rds.fact_cdd2_checks
    ;;

  dimension: cdd2_check_id {
    alias: [cdd2_check_id]
    type: number
    primary_key: yes
    sql: ${TABLE}."CDD2_CHECK_ID" ;;
  }

  dimension_group: created {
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: screening_id {
    type: number
    sql: ${TABLE}."SCREENING_ID" ;;
  }

  dimension: check_type {
    type: string
    sql: ${TABLE}."CHECK_TYPE" ;;
  }

  dimension_group: updated {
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }


##### Measures #####


  measure: count_checks {
    type: count_distinct
    sql: ${cdd2_check_id} ;;
  }
}
