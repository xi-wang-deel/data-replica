view: fact_hofy_equipments {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_HOFY_EQUIPMENTS"
    ;;

  dimension: hofy_equipment_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."HOFY_EQUIPMENT_ID" ;;
  }


  dimension: assignment_id {
    type: string
    sql: ${TABLE}."ASSIGNMENT_ID" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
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

  dimension: rental_term {
    type: string
    sql: ${TABLE}."RENTAL_TERM" ;;
  }

  dimension_group: updated_at {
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

  dimension: variant_id {
    type: string
    sql: ${TABLE}."VARIANT_ID" ;;
  }

  measure: count_equipments {
    type: count
    drill_fields: []
  }

  measure: count_distinct_contracts {
    type: count_distinct
    sql:  ${contract_id} ;;
    drill_fields: [contract_id]
  }
}
