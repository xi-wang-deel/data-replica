view: deel_mobility_visas {
    sql_table_name:
        -- if dev -- dev_analytics.dbt_mobility.deel_mobility_visas
        -- if prod -- analytics.dbt_mobility.deel_mobility_visas
    ;;

  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: string
    sql: ${TABLE}."ID" ;;
    label: "Visa ID"
  }

  dimension: applicant_id {
    type: string
    sql: ${TABLE}."APPLICANT_ID" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: type_id {
    type: string
    sql: ${TABLE}."TYPE_ID" ;;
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

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: visa_type {
    type: string
    sql: ${TABLE}."VISA_TYPE" ;;
  }

  dimension: is_sponsored_by_deel {
    type: yesno
    sql: ${TABLE}."IS_SPONSORED_BY_DEEL" ;;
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
      created_date,
      contract_id
    ]
  }
}
