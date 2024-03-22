view: dim_team {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.dim_team
    -- if prod -- analytics.dbt_postgres_rds.dim_team
    ;;

  dimension: amount_flat {
    type: number
    sql: ${TABLE}."AMOUNT_FLAT" ;;
  }

  dimension: amount_free {
    type: number
    sql: ${TABLE}."AMOUNT_FREE" ;;
  }

  dimension: amount_per_contract {
    type: number
    sql: ${TABLE}."AMOUNT_PER_CONTRACT" ;;
  }

  dimension: amount_per_equipment {
    type: number
    sql: ${TABLE}."AMOUNT_PER_EQUIPMENT" ;;
  }

  dimension: company {
    type: string
    sql: ${TABLE}."COMPANY" ;;
  }

  dimension: company_id {
    type: number
    sql: ${TABLE}."COMPANY_ID" ;;
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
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

  dimension: deel_fee_percent {
    type: number
    sql: ${TABLE}."DEEL_FEE_PERCENT" ;;
  }

  dimension: invoicereviewdays {
    type: number
    sql: ${TABLE}."INVOICEREVIEWDAYS" ;;
  }

  dimension: is_auto_pay_enabled {
    type: yesno
    sql: ${TABLE}."IS_AUTO_PAY_ENABLED" ;;
  }

  dimension: is_deel_shield {
    type: yesno
    sql: ${TABLE}."IS_DEEL_SHIELD" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: owner_id {
    type: number
    sql: ${TABLE}."OWNER_ID" ;;
  }

  dimension: pic_url {
    type: string
    sql: ${TABLE}."PIC_URL" ;;
  }

  dimension: team_id {
    type: number
    sql: ${TABLE}."TEAM_ID" ;;
  }

  dimension: is_hris_approve_enabled {
    type: yesno
    sql: ${TABLE}."IS_HRIS_APPROVE_ENABLED" ;;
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

  measure: count {
    type: count
    drill_fields: [name]
  }

  measure: count_auto_pay_enabled {
    type: count
    filters: [is_auto_pay_enabled: "true"]
    drill_fields: [name]
  }
}
