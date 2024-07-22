view: dim_terminations {
  sql_table_name: "DBT_EMPLOYEES"."DIM_TERMINATIONS" ;;

  dimension: contract_id {
    type: string
    primary_key: yes
    sql: ${TABLE}."CONTRACT_ID" ;;
  }
  dimension: contract_type_main {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE_MAIN" ;;
  }
  dimension: is_termination_addressable {
    type: yesno
    sql: ${TABLE}."IS_TERMINATION_ADDRESSABLE" ;;
  }
  dimension_group: termination_created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."TERMINATION_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: termination_description {
    type: string
    sql: ${TABLE}."TERMINATION_DESCRIPTION" ;;
  }
  dimension_group: termination_end {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."TERMINATION_END_DATE" ;;
  }
  dimension: termination_reason {
    type: string
    sql: ${TABLE}."TERMINATION_REASON" ;;
  }
  dimension: termination_impact {
    type: string
    sql: ${TABLE}."TERMINATION_IMPACT" ;;
  }
  dimension_group: termination_updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."TERMINATION_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  measure: count {
    type: count
  }

  measure: count_distinct_contracts {
    type: count_distinct
    sql: ${contract_id} ;;
  }

}
