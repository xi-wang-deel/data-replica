view: dim_treasury_external_financial_account {
  sql_table_name: "DBT_TREASURY"."DIM_TREASURY_EXTERNAL_FINANCIAL_ACCOUNT"
    ;;

  dimension: account_number {
    type: string
    sql: ${TABLE}."ACCOUNT_NUMBER" ;;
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

  dimension: external_financial_account_id {
    type: number
    sql: ${TABLE}."EXTERNAL_FINANCIAL_ACCOUNT_ID" ;;
  }

  dimension: external_legal_entity_id {
    type: number
    sql: ${TABLE}."EXTERNAL_LEGAL_ENTITY_ID" ;;
  }

  dimension: iban {
    type: string
    sql: ${TABLE}."IBAN" ;;
  }

  dimension: metadata {
    type: string
    sql: ${TABLE}."METADATA" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: swift {
    type: string
    sql: ${TABLE}."SWIFT" ;;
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

  ##############
  #---DETAIL---#
  ##############

  set: detail {
    fields: [external_financial_account_id, created_time, name, account_number, iban, swift]
  }

  ################
  #---MEASURES---#
  ################

  measure: count {
    type: count
    drill_fields: [detail*]
  }
}
