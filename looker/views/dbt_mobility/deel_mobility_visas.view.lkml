view: deel_mobility_visas {
  sql_table_name: "DBT_MOBILITY"."DEEL_MOBILITY_VISAS"
    ;;
  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: string
    sql: ${TABLE}."ID" ;;
  }

  dimension: applicant_id {
    type: string
    sql: ${TABLE}."APPLICANT_ID" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }
  
  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: is_sponsored_by_deel {
    type: yesno
    sql: ${TABLE}."IS_SPONSORED_BY_DEEL" ;;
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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension_group: expiration {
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
    sql: ${TABLE}."EXPIRATION_DATE" ;;
  }

  dimension: type_id {
    type: string
    sql: ${TABLE}."TYPE_ID" ;;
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
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  dimension: visa_type {
    type: string
    sql: ${TABLE}."VISA_TYPE" ;;
  }

  measure: count {
    type: count
    drill_fields: [id]
  }
}
