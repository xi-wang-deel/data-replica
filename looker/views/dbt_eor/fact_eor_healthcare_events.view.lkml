view: fact_eor_healthcare_events {
  sql_table_name: "DBT_EOR"."FACT_EOR_HEALTHCARE_EVENTS"
    ;;

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension_group: event_timestamp {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."EVENT_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension: event_type {
    type: string
    sql: ${TABLE}."EVENT_TYPE" ;;
  }

  dimension: unique_key {
    type: string
    hidden: yes
    primary_key: yes
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
