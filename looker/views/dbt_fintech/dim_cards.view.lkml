view: dim_cards {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_cards.dim_card
    -- if prod -- analytics.dbt_deel_cards.dim_card
    ;;

  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: number
    sql: ${TABLE}."CARD_ID" ;;
  }

  dimension: card_user_id {
    type: number
    sql: ${TABLE}."CARD_USER_ID" ;;
  }

  dimension: external_card_id {
    type: string
    sql: ${TABLE}."EXTERNAL_CARD_ID" ;;
  }

  dimension: logo_id {
    type: string
    sql: ${TABLE}."LOGO_ID" ;;
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}."IS_ACTIVE" ;;
  }

  dimension: is_blocked {
    type: yesno
    sql: ${TABLE}."IS_BLOCKED" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
    description: "Physical or virtual."
  }

  dimension: card_issuer {
    type: string
    sql: ${TABLE}."CARD_ISSUER" ;;
    description: "Identifies if issuer is NIUM (1) or Airwallex (2)."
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

  dimension: delivery_address_id {
    type: string
    sql: ${TABLE}."DELIVERY_ADDRESS_ID" ;;
    description: "Address where the card should be delivered."
  }

  measure: count {
    type: count
    drill_fields: [id]
  }

  measure: count_active {
    type: sum
    sql: case
          when ${is_active} = 'true' then 1
          else 0
        end;;
    drill_fields: [id, type]
  }
}
