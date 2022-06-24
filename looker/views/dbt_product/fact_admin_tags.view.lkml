view: fact_admin_tags {
  sql_table_name: "DBT_PRODUCT"."FACT_ADMIN_TAGS"
    ;;
  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: number
    sql: ${TABLE}."ID" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: creator_id {
    type: number
    sql: ${TABLE}."CREATOR_ID" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension_group: tag_assigned {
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
    sql: CAST(${TABLE}."TAG_ASSIGNED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: tag_created {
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
    sql: CAST(${TABLE}."TAG_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: tag_description {
    type: string
    sql: ${TABLE}."TAG_DESCRIPTION" ;;
  }

  dimension: tag_id {
    type: number
    sql: ${TABLE}."TAG_ID" ;;
  }

  dimension: tag_name {
    type: string
    sql: ${TABLE}."TAG_NAME" ;;
  }

  measure: count {
    type: count
    drill_fields: [id, tag_name]
  }
}
