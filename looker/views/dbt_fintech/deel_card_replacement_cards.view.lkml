view: deel_card_replacement_cards {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_cards.deel_card_replacement_cards
    -- if prod -- analytics.dbt_deel_cards.deel_card_replacement_cards
    ;;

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

  dimension_group: deleted {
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
    sql: CAST(${TABLE}."DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: original_card_id {
    type: number
    sql: ${TABLE}."ORIGINAL_CARD_ID" ;;
  }

  dimension: physical_replacement_card_id {
    type: number
    sql: ${TABLE}."PHYSICAL_REPLACEMENT_CARD_ID" ;;
  }

  dimension_group: physical_replacement_card_offer_rejected {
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
    sql: CAST(${TABLE}."PHYSICAL_REPLACEMENT_CARD_OFFER_REJECTED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: replacement_card_id {
    type: number
    sql: ${TABLE}."REPLACEMENT_CARD_ID" ;;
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

  dimension: virtual_replacement_card_id {
    type: number
    sql: ${TABLE}."VIRTUAL_REPLACEMENT_CARD_ID" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
