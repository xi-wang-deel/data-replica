view: legalpad_salesforce_pricebook {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_sales_legalpad.legalpad_salesforce_pricebook
    -- if prod -- analytics.dbt_sales_legalpad.legalpad_salesforce_pricebook
    ;;

  dimension: is_active {
    type: yesno
    sql: ${TABLE}."IS_ACTIVE" ;;
  }

  dimension_group: last_modified {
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
    sql: ${TABLE}."LAST_MODIFIED_DATE" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: pricebook_2_id {
    type: string
    sql: ${TABLE}."PRICEBOOK_2_ID" ;;
  }

  dimension: pricebook_2_name {
    type: string
    sql: ${TABLE}."PRICEBOOK_2_NAME" ;;
  }

  dimension: pricebook_entry_id {
    type: string
    sql: ${TABLE}."PRICEBOOK_ENTRY_ID" ;;
  }

  dimension: pricebook_id {
    type: string
    sql: ${TABLE}."PRICEBOOK_ID" ;;
  }

  dimension: pricebook_is_active {
    type: yesno
    sql: ${TABLE}."PRICEBOOK_IS_ACTIVE" ;;
  }

  dimension: product_2_id {
    type: string
    sql: ${TABLE}."PRODUCT_2_ID" ;;
  }

  dimension: product_id {
    type: string
    sql: ${TABLE}."PRODUCT_ID" ;;
  }

  dimension: product_name {
    type: string
    sql: ${TABLE}."PRODUCT_NAME" ;;
  }

  dimension: product_type {
    primary_key: yes
    type: string
    sql: ${TABLE}."PRODUCT_TYPE" ;;
  }

  dimension: unit_price {
    type: number
    sql: ${TABLE}."UNIT_PRICE" ;;
  }

  measure: count {
    type: count
    drill_fields: [name, pricebook_2_name, product_name]
  }

  measure: sum_price {
    type: sum
    sql: ${TABLE}."UNIT_PRICE" ;;
  }
}
