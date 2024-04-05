view: legalpad_opportunities_with_product_line_items {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_sales_legalpad.legalpad_opportunities_with_product_line_items
    -- if prod -- analytics.dbt_sales_legalpad.legalpad_opportunities_with_product_line_items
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
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."OPPLINEITEM_CREATED_DATE"  ;;
  }

  dimension: opportunity_id {
    type: string
    sql: ${TABLE}."OPPORTUNITY_ID" ;;
  }

  dimension: opportunity_line_item_id {
    type: string
    primary_key: yes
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

####################################
######## Measures ##################
####################################

  measure: count {
    type: count
    drill_fields: [opp_line_item_drill_set*]
  }

  measure: count_all_products {
    type: sum
    drill_fields: [opp_line_item_drill_set*]
    sql: ${quantity} ;;
  }

  measure: sum_list_price {
    type: sum
    drill_fields: [opp_line_item_drill_set*]
    sql: ${list_price} ;;
  }

####################################
######## Sets ##################
####################################

set: opp_line_item_drill_set {
  fields: [opportunity_name, owner_name, product_name, product_type, line_item_name, quantity, list_price]
}
}
