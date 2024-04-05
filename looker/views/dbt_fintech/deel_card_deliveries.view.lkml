view: deel_card_deliveries {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_cards.deel_card_deliveries
    -- if prod -- analytics.dbt_deel_cards.deel_card_deliveries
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
      time,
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

  ###### CUSTOM DIMENSIONS ###########

  dimension: hours_from_order_to_sent{
    type: number
    sql: datediff(minute, ${order_time}, ${sent_time})/60 ;;
    description: "Time in hours from card order to sent."
  }

  ###### MEASURES #########

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: count_delivered {
    type: count_distinct
    filters: {
      field: is_delivered
      value: "Yes"
    }
    sql: ${delivery_id};;
    drill_fields: [detail*]
  }

  measure: pct_delivered {
    label: "% Delivered"
    type: number
    sql: 1.00 * ${count_delivered}/nullif(${count},0) ;;
    drill_fields: [detail*]
    value_format_name: percent_1
  }

  #######################


  # ----- Sets of fields for drilling ------
  set: detail {
    fields: [
      card_id,
      delivery_id,
      sent_time.id,
      brands.is_delivered,
    ]
  }

}
