view: deel_card_deliveries {
  sql_table_name: "DBT_DEEL_CARDS"."DEEL_CARD_DELIVERIES"
    ;;

  dimension: card_id {
    type: number
    sql: ${TABLE}."CARD_ID" ;;
  }

  dimension: carrier {
    type: string
    sql: ${TABLE}."CARRIER" ;;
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

  dimension: delivery_address_id {
    type: number
    sql: ${TABLE}."DELIVERY_ADDRESS_ID" ;;
  }

  dimension: delivery_id {
    type: number
    sql: ${TABLE}."DELIVERY_ID" ;;
  }

  dimension: is_delivered {
    type: yesno
    sql: ${TABLE}."IS_DELIVERED" ;;
  }

  dimension: is_sent {
    type: yesno
    sql: ${TABLE}."IS_SENT" ;;
  }

  dimension_group: order {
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
    sql: ${TABLE}."ORDER_DATE" ;;
  }

  dimension: recipient_id {
    type: number
    sql: ${TABLE}."RECIPIENT_ID" ;;
  }

  dimension_group: sent {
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
    sql: CAST(${TABLE}."SENT_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: tracking_number {
    type: string
    sql: ${TABLE}."TRACKING_NUMBER" ;;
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
    drill_fields: []
  }
}
