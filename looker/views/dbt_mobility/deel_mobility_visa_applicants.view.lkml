view: deel_mobility_visa_applicants {
  sql_table_name: "DBT_MOBILITY"."DEEL_MOBILITY_VISA_APPLICANTS"
    ;;
  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: string
    sql: ${TABLE}."ID" ;;
  }

  dimension_group: birth {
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
    sql: ${TABLE}."BIRTH_DATE" ;;
  }

  dimension: citizenship {
    type: string
    sql: ${TABLE}."CITIZENSHIP" ;;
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

  dimension: dependents {
    type: number
    sql: ${TABLE}."DEPENDENTS" ;;
  }

  dimension: first_name {
    type: string
    sql: ${TABLE}."FIRST_NAME" ;;
  }

  dimension: highest_education_level {
    type: string
    sql: ${TABLE}."HIGHEST_EDUCATION_LEVEL" ;;
  }

  dimension: last_name {
    type: string
    sql: ${TABLE}."LAST_NAME" ;;
  }

  dimension: linked_in_url {
    type: string
    sql: ${TABLE}."LINKED_IN_URL" ;;
  }

  dimension: nationality {
    type: string
    sql: ${TABLE}."NATIONALITY" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: residence_country {
    type: string
    sql: ${TABLE}."RESIDENCE_COUNTRY" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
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

  measure: count {
    type: count
    drill_fields: [id, first_name, last_name]
  }
}
