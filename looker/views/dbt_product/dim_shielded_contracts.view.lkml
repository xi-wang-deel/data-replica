view: dim_shielded_contracts {
  sql_table_name: "DBT_PRODUCT"."DIM_SHIELDED_CONTRACTS"
    ;;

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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: is_shield_deposit_required_before_sign {
    type: yesno
    sql: ${TABLE}."IS_SHIELD_DEPOSIT_REQUIRED_BEFORE_SIGN" ;;
  }

  dimension: shield_agreement_datum_id {
    type: number
    sql: ${TABLE}."SHIELD_AGREEMENT_DATUM_ID" ;;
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
    drill_fields: []
  }
}
