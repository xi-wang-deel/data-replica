view: dim_contract_creator {
  sql_table_name: "DBT_POSTGRES_RDS"."DIM_CONTRACT_CREATOR"
    ;;
  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: number
    sql: ${TABLE}."CONTRACT_CREATOR_ID" ;;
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

  dimension: email {
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }

  dimension: domain {
    type: string
    sql: ${TABLE}."DOMAIN" ;;
  }

  dimension: domain_type {
    type: string
    sql: ${TABLE}."DOMAIN_TYPE" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: country_code {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY_CODE" ;;
  }

  measure: count {
    type: count
    drill_fields: [id, name]
  }
}
