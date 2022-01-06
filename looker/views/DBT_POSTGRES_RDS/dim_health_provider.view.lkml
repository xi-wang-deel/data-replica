view: dim_health_provider {
  sql_table_name: "DBT_POSTGRES_RDS"."DIM_HEALTH_PROVIDER"
    ;;
  drill_fields: [health_provider_id, name]

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  dimension: health_provider_id {
    type: number
    sql: ${TABLE}."HEALTH_PROVIDER_ID" ;;
    primary_key: yes
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: home_page_url {
    type: string
    sql: ${TABLE}."HOME_PAGE_URL" ;;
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

  set: detail {
    fields: [
      health_provider_id,
      name,
      home_page_url
    ]
  }
}
