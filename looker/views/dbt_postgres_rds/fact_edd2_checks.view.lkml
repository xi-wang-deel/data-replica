view: fact_edd2_checks {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_EDD2_CHECKS"
    ;;

  dimension: edd2_check_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."EDD2_CHECK_ID" ;;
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
    sql: ${TABLE}.CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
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
    sql: ${TABLE}.CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }


##### Measures #####


  measure: count_checks {
    type: count_distinct
    sql: ${edd2_check_id} ;;
  }
}
