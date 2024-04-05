view: fact_cards_rfis {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_cards.fact_cards_rfis
    -- if prod -- analytics.dbt_deel_cards.fact_cards_rfis
    ;;

  dimension: card_rfi_id {
    type: number
    sql: ${TABLE}."CARD_RFI_ID" ;;
  }

  dimension: card_user_id {
    type: number
    sql: ${TABLE}."CARD_USER_ID" ;;
  }

  dimension: external_id {
    type: string
    sql: ${TABLE}."EXTERNAL_ID" ;;
  }

  dimension: external_service {
    type: string
    sql: ${TABLE}."EXTERNAL_SERVICE" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: remarks {
    type: string
    sql: ${TABLE}."REMARKS" ;;
  }

  dimension: is_mandatory {
    type: string
    sql: ${TABLE}."IS_MANDATORY" ;;
  }

  dimension: is_provided {
    type: string
    sql: ${TABLE}."IS_PROVIDED" ;;
  }

  dimension_group: created_at {
    type: time
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension_group: updated_at {
    type: time
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  set: detail {
    fields: [
      card_rfi_id,
      card_user_id,
      external_id,
      external_service,
      type,
      description,
      remarks,
      is_mandatory,
      is_provided,
      created_at_time,
      updated_at_time
    ]
  }

  measure: count {
    type: count
    drill_fields: [detail*]
  }
}
