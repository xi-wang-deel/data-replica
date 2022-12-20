view: legalpad_opportunities_with_product_line_items {
  sql_table_name: "DBT_SALES_LEGALPAD"."LEGALPAD_OPPORTUNITIES_WITH_PRODUCT_LINE_ITEMS"
    ;;

  dimension_group: close {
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
    sql: ${TABLE}."CLOSE_DATE" ;;
  }

  dimension: line_item_name {
    type: string
    sql: ${TABLE}."LINE_ITEM_NAME" ;;
  }

  dimension: list_price {
    type: number
    sql: ${TABLE}."LIST_PRICE" ;;
  }

  dimension_group: opplineitem_created {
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
    sql: ${TABLE}.CAST(${TABLE}."OPPLINEITEM_CREATED_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: opportunity_id {
    type: string
    sql: ${TABLE}."OPPORTUNITY_ID" ;;
  }

  dimension: opportunity_line_item_id {
    type: string
    sql: ${TABLE}."OPPORTUNITY_LINE_ITEM_ID" ;;
  }

  dimension: opportunity_name {
    type: string
    sql: ${TABLE}."OPPORTUNITY_NAME" ;;
  }

  dimension: owner_name {
    type: string
    sql: ${TABLE}."OWNER_NAME" ;;
  }

  dimension: pricebook_product_id {
    type: string
    sql: ${TABLE}."PRICEBOOK_PRODUCT_ID" ;;
  }

  dimension: probability {
    type: number
    sql: ${TABLE}."PROBABILITY" ;;
  }

  dimension: product_2_id {
    type: string
    sql: ${TABLE}."PRODUCT_2_ID" ;;
  }

  dimension: product_name {
    type: string
    sql: ${TABLE}."PRODUCT_NAME" ;;
  }

  dimension: product_type {
    type: string
    sql: ${TABLE}."PRODUCT_TYPE" ;;
  }

  dimension: quantity {
    type: number
    sql: ${TABLE}."QUANTITY" ;;
  }

  dimension: stage {
    type: string
    sql: ${TABLE}."STAGE" ;;
  }

  measure: count {
    type: count
    drill_fields: [product_name, owner_name, opportunity_name, line_item_name]
  }
}
