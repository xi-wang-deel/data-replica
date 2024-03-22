view: deel_mobility_visa_applicants {
    sql_table_name:
    -- if dev -- dev_analytics.dbt_mobility.deel_mobility_visa_applicants
    -- if prod -- analytics.dbt_mobility.deel_mobility_visa_applicants
    ;;

  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: string
    sql: ${TABLE}."ID" ;;
    label: "Applicant ID"
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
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
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CREATED_AT" ;;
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
    convert_tz: no
    datatype: date
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  dimension: citizenship {
    type: string
    sql: ${TABLE}."CITIZENSHIP" ;;
  }

  dimension: dependents {
    type: number
    sql: ${TABLE}."DEPENDENTS" ;;
  }

  dimension: first_name {
    type: string
    sql: ${TABLE}."FIRST_NAME" ;;
  }

  dimension: last_name {
    type: string
    sql: ${TABLE}."LAST_NAME" ;;
  }

  dimension: highest_education_level {
    type: string
    sql: ${TABLE}."HIGHEST_EDUCATION_LEVEL" ;;
  }

  dimension: linked_in_url {
    type: string
    sql: ${TABLE}."LINKED_IN_URL" ;;
  }

  dimension: nationality {
    type: string
    sql: ${TABLE}."NATIONALITY" ;;
  }

  dimension: residence_country {
    type: string
    sql: ${TABLE}."RESIDENCE_COUNTRY" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

#### MEASURES ####

  measure: count {
    type: count
    drill_fields: [drill_set*]
  }

#### SETS ####

  set: drill_set {
    fields: [
      id,
      first_name,
      last_name,
      created_date
    ]
  }
}
